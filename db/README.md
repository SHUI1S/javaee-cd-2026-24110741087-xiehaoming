# 数据库初始化脚本

数据库名为 `dm_study`，字符集为 `utf8mb4`，存储引擎为 `InnoDB`。

## 执行顺序

1. 执行建库建表脚本：

```bash
mysql -u root -p < db/schema.sql
```

2. 执行初始化数据脚本：

```bash
mysql -u root -p < db/data.sql
```

也可以在 Navicat、DBeaver、MySQL Workbench 中依次打开并执行：

- `db/schema.sql`：创建数据库、用户表、题库表、错题表、外键约束和错题分析视图 `v_wrong_question_analysis`。
- `db/data.sql`：写入管理员、学生、题目和错题示例数据。

## 测试账号

| 用户名 | 密码 | 角色 |
| --- | --- | --- |
| `admin` | `123456` | 管理员 |
| `student` | `123456` | 学生 |

密码在数据库中保存为 SHA-256 加盐哈希，不保存明文。

## 重复执行说明

`schema.sql` 会临时关闭外键检查，并按照 `wrong_question`、`question`、`user` 的顺序删除旧表后重新创建，因此可以重复执行。执行 `data.sql` 前请确认已执行 `schema.sql`；重复执行数据脚本前，建议重新执行 `schema.sql` 清空旧数据。
