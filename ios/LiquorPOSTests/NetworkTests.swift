import XCTest
@testable import LiquorPOS

// MARK: - 可注入的 Mock 传输层（拦截 URLSession，无需真实后端）

final class MockURLProtocol: URLProtocol {
    /// 每个请求由该 handler 决定返回什么响应。
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = MockURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: NSError(domain: "MockURLProtocol", code: -1))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

extension URLSession {
    static func mockSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}

private func okResponse() -> HTTPURLResponse {
    HTTPURLResponse(url: URL(string: "http://mock.local/")!, statusCode: 200, httpVersion: nil, headerFields: nil)!
}

// MARK: - Fixtures

private struct EchoItem: Decodable, Equatable {
    let id: Int
    let name: String
}

// MARK: - APIClient 网络层测试

final class APIClientTests: XCTestCase {
    var client: APIClient!

    override func setUp() {
        super.setUp()
        MockURLProtocol.requestHandler = nil
        client = APIClient(session: .mockSession(), tokenStore: TokenStore())
    }

    override func tearDown() {
        MockURLProtocol.requestHandler = nil
        super.tearDown()
    }

    func testSuccessDecodesEnvelopeAndUnwraps() async throws {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":true,"message":"ok","data":{"id":1,"name":"x"},"request_id":"r"}"#.data(using: .utf8)!
            return (okResponse(), body)
        }
        let item: EchoItem = try await client
            .request(path: "/api/v2/echo", responseType: APIEnvelope<EchoItem>.self)
            .unwrap()
        XCTAssertEqual(item, EchoItem(id: 1, name: "x"))
    }

    func testNon2xxThrowsAPIErrorWithServerMessage() async {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":false,"message":"参数错误","data":null,"request_id":"r"}"#.data(using: .utf8)!
            return (HTTPURLResponse(url: URL(string: "http://mock.local/")!, statusCode: 400, httpVersion: nil, headerFields: nil)!, body)
        }
        do {
            _ = try await client.request(path: "/x", responseType: APIEnvelope<EchoItem>.self)
            XCTFail("应抛出 APIError.api")
        } catch let e as APIError {
            guard case .api(_, _, let message, _) = e else { return XCTFail("期望 .api，实际 \(e)") }
            XCTAssertEqual(message, "参数错误")
        } catch {
            XCTFail("非预期错误 \(error)")
        }
    }

    func test401WithoutRefreshTokenThrowsUnauthorized() async {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":false,"message":"unauth","data":null,"request_id":"r"}"#.data(using: .utf8)!
            return (HTTPURLResponse(url: URL(string: "http://mock.local/")!, statusCode: 401, httpVersion: nil, headerFields: nil)!, body)
        }
        do {
            _ = try await client.request(path: "/x", responseType: APIEnvelope<EchoItem>.self)
            XCTFail("应抛出 APIError.unauthorized")
        } catch let e as APIError {
            guard case .unauthorized = e else { return XCTFail("期望 .unauthorized，实际 \(e)") }
        } catch {
            XCTFail("非预期错误 \(error)")
        }
    }

    func testNetworkFailureThrowsNetworkError() async {
        MockURLProtocol.requestHandler = { _ in throw URLError(.timedOut) }
        do {
            _ = try await client.request(path: "/x", responseType: APIEnvelope<EchoItem>.self)
            XCTFail("应抛出 APIError.network")
        } catch let e as APIError {
            guard case .network = e else { return XCTFail("期望 .network，实际 \(e)") }
        } catch {
            XCTFail("非预期错误 \(error)")
        }
    }

    func testHttp200ButEnvelopeSuccessFalseUnwrapThrowsServer() async {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":false,"message":"业务失败","data":null,"request_id":"r"}"#.data(using: .utf8)!
            return (okResponse(), body)
        }
        do {
            let env = try await client.request(path: "/x", responseType: APIEnvelope<EchoItem>.self)
            _ = try env.unwrap()
            XCTFail("应抛出 APIError.server")
        } catch let e as APIError {
            guard case .server(let msg) = e else { return XCTFail("期望 .server，实际 \(e)") }
            XCTAssertEqual(msg, "业务失败")
        } catch {
            XCTFail("非预期错误 \(error)")
        }
    }
}

// MARK: - APIEnvelope 解包测试

final class EnvelopeTests: XCTestCase {
    func testUnwrapReturnsDataWhenSuccess() throws {
        let env = APIEnvelope(success: true, message: "ok", data: EchoItem(id: 1, name: "x"), requestId: "")
        let item = try env.unwrap()
        XCTAssertEqual(item, EchoItem(id: 1, name: "x"))
    }

    func testUnwrapThrowsWhenSuccessFalse() {
        let env = APIEnvelope<EchoItem>(success: false, message: "nope", data: nil, requestId: "r")
        XCTAssertThrowsError(try env.unwrap())
    }
}

// MARK: - LiquorPOSRepository 业务数据测试（Repository 受 @MainActor 约束，测试方法标注 @MainActor）

final class RepositoryTests: XCTestCase {
    @MainActor
    func testFetchProductsDecodesItems() async {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":true,"message":"ok","data":{"items":[{"id":1,"name":"茅台","code":"M","type":"bottle","unit":"瓶"}],"pagination":{"page":1,"page_size":20,"total":1,"total_pages":1},"actions":{}},"request_id":"r"}"#.data(using: .utf8)!
            return (okResponse(), body)
        }
        let repo = LiquorPOSRepository(client: APIClient(session: .mockSession(), tokenStore: TokenStore()))
        let products = await repo.fetchProducts()
        XCTAssertEqual(products.count, 1)
        XCTAssertEqual(products.first?.name, "茅台")
    }

    @MainActor
    func testFetchPurchaseOrdersDecodesItems() async {
        MockURLProtocol.requestHandler = { _ in
            let body = #"{"success":true,"message":"ok","data":{"items":[{"id":1,"status":"draft","purchase_no":"PO1","supplier_name":"S","created_at":"2026-01-01"}],"pagination":{"page":1,"page_size":20,"total":1,"total_pages":1},"actions":{}},"request_id":"r"}"#.data(using: .utf8)!
            return (okResponse(), body)
        }
        let repo = LiquorPOSRepository(client: APIClient(session: .mockSession(), tokenStore: TokenStore()))
        let orders = await repo.fetchPurchaseOrders()
        XCTAssertEqual(orders.count, 1)
        XCTAssertEqual(orders.first?.number, "PO1")
    }
}
