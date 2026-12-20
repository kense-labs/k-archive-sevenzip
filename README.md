# k-archive-sevenzip

K0293 · 多文件解包 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

7z 签名头 (37 7A BC AF 27 1C) 校验、下一头偏移边界检查与安全条目路径解包（严格阻断 ../ 与绝对路径穿越）。

## 架构与安装

根门面 [`archive_sevenzip.k`](archive_sevenzip.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_sevenzip;`：

```sh
k add kense-labs/k-archive-sevenzip --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_sevenzip.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 7z 魔数、版本、安全路径、../ 穿越路径、绝对路径与载荷越界共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
