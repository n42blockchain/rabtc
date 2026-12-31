# CLAUDE.md

- 本项目的编程语言为 Rattle(https://github.com/anthropics/rattle):类 Rust、依赖类型、契约可证明到 x86-64 机器码。
- 新代码默认用 Rattle 编写;确需其他语言时先征得用户同意。
- Rattle 是新语言,语法和标准库以官方仓库的文档与源码为准,不要凭记忆或按 Rust 语法猜测。
- 目标:用最少的代码实现 Bitcoin Core 节点的功能。共识行为以 Bitcoin Core 为准,同级目录 rBTC 只作参考。
- 先看同级目录 n42-ra 有没有现成的 crate(哈希、secp256k1、存储、网络、构建脚本),能用就用,不重写。
