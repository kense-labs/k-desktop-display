# k-desktop-display

K1322 · 多显示器管理 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从调用者的已连接套接字执行小端 X11 握手，支持空认证或调用者提供的 16 字节 cookie，最多 16 个逻辑屏幕。记录显示选择、焦点和重连偏好。调用者负责关闭连接。端到端用独立 K 进程模拟两屏协议，未运行真实 X 服务器、认证路径或 RandR 物理显示器枚举。另用 K 随附 gfx 包两次打开隐藏原生窗口，注入键盘焦点并检查关闭后迟到通知。复现需桌面会话及随附 gfx 的构建依赖，不改变物理显示设置。

## 使用与验证

在消费项目运行 `k add kense-labs/k-desktop-display` 和 `k lock`，然后在源码中使用 `import desktop_display;`。

[实现](desktop_display.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两屏 Setup 正文，逐长度 0–115，正常、重复根窗口、零宽、声明额外深度四种结构。以已知长度和字段独立判定，失败保持旧屏幕数。切换、关闭、旧焦点通知及重新连接见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
