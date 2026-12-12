# 有限域契约验证

- 实现提交 `0cdaae3486aa8aeb2f321ed1b1bf023978eb6122`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从调用者的已连接套接字执行小端 X11 握手，支持空认证或调用者提供的 16 字节 cookie，最多 16 个逻辑屏幕。记录显示选择、焦点和重连偏好。调用者负责关闭连接。端到端用独立 K 进程模拟两屏协议，未运行真实 X 服务器、认证路径或 RandR 物理显示器枚举。另用 K 随附 gfx 包两次打开隐藏原生窗口，注入键盘焦点并检查关闭后迟到通知。复现需桌面会话及随附 gfx 的构建依赖，不改变物理显示设置。
- [独立判据及枚举](model.k) 生成 464 个观察值，期望为真的有 1 个，为假的有 463 个。
- 输入边界为两屏 Setup 正文，逐长度 0–115，正常、重复根窗口、零宽、声明额外深度四种结构。以已知长度和字段独立判定，失败保持旧屏幕数。切换、关闭、旧焦点通知及重新连接见端到端。
- 契约文件 SHA-256 为 `6e04557871c6256e6af9a8d71562bcf46b84fad70b3bf8d95561941e3ed32934`。

## 结果

```text
states: 927 generated, 464 distinct, 0 left on queue, depth 2
actions (times enabled): Done=463 Evaluate=463
VERDICT: PASS
states: 929 generated, 465 distinct, 0 left on queue, depth 2
actions (times enabled): Done=464 Evaluate=464
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `m.w == 0` 改为 `m.w < 0` 后，第 344 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
