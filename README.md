# k-fs-sparse

K0116 · 稀疏文件操作 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

稀疏文件数据区段映射表，按块追踪已分配数据区与隐式零洞，支持打洞与窗口内数据区段聚合查询。

## 架构与安装

根门面 [`fs_sparse.k`](fs_sparse.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_sparse;`：

```sh
k add kense-labs/k-fs-sparse --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_sparse.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：在 16 块文件写入两段数据并打洞后，枚举窗口起点 -1..16 与终点 0..17，核对区段计数与已分配字节和。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
