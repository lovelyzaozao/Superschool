# 个人点赞/收藏与数据库说明

## 功能说明

- **求助详情页**：用户点击「点赞」或「收藏」时，后端会：
  - **点赞**：在 `help_like` 表中插入一条 `(help_id, user_id)`，并更新 `help.like_count`。
  - **收藏**：在 `help_favorite` 表中插入一条 `(help_id, user_id)`，并更新 `help.favorite_count`。
- **个人主页**：「我的点赞」「我的收藏」从 `help_like`、`help_favorite` 按当前用户的 `user_id` 查询，得到该用户已点赞/已收藏的求助列表并展示。

因此，**已点赞或已收藏的内容会自动进入个人点赞/收藏内容**，无需额外操作。

## 需要执行的数据库脚本

1. 若尚未建过求助相关表，先执行：`add_help_tables.sql`（以及如需 `add_help_like_favorite_share.sql` 为 `help` 表增加点赞数、收藏数、转发数字段）。
2. **个人点赞/收藏依赖**：执行 **`add_help_like_favorite_tables.sql`**，会创建：
   - `help_like`：求助点赞记录（谁对哪条求助点了赞）
   - `help_favorite`：求助收藏记录（谁对哪条求助点了收藏）

执行后重启后端，个人主页即可正常显示「我的点赞」「我的收藏」内容。
