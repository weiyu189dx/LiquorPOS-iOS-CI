# LiquorPOS iOS

LiquorPOS 的 iOS 客户端公开构建镜像。

本仓库由私有主仓库自动同步，仅包含：

- iOS 客户端源码；
- iOS 单元测试与不依赖私有服务端的 UI 冒烟测试；
- XcodeGen 工程定义；
- GitHub Actions 公共构建配置。

本仓库不包含服务端、管理后台、数据库、生产环境配置、签名证书、Provisioning Profile、App Store Connect 密钥或 TestFlight 发布流程。

## 构建

GitHub Actions 会在 macOS Runner 上完成：

1. 使用 XcodeGen 生成工程；
2. 编译模拟器版本；
3. 执行单元测试；
4. 执行不依赖私有后端的 UI 启动测试；
5. 执行无签名真机 SDK 编译检查。

## 安全说明

客户端不保存生产密钥。正式 API 地址与运行环境配置由私有发布流程注入。

## 版权

Copyright © LiquorPOS. All rights reserved.

除非版权所有者另行书面授权，本仓库公开可见不代表授予复制、修改、分发或商业使用许可。
