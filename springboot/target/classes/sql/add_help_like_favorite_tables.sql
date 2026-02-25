-- ============================================================
-- 个人点赞/收藏功能依赖表
-- 执行本脚本后：用户在求助详情页点击「点赞」或「收藏」会写入本表，
-- 个人主页「我的点赞」「我的收藏」从本表按 user_id 查询展示。
-- 每位用户每条求助只能点一次赞/收藏一次，再次点击为取消（删除记录）。
-- ============================================================
USE superschool4;

-- 求助点赞记录表
CREATE TABLE IF NOT EXISTS `help_like` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `help_id` BIGINT NOT NULL COMMENT '求助ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_help_user_like` (`help_id`, `user_id`),
    KEY `idx_help_id` (`help_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='求助点赞记录';

-- 求助收藏记录表
CREATE TABLE IF NOT EXISTS `help_favorite` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `help_id` BIGINT NOT NULL COMMENT '求助ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_help_user_favorite` (`help_id`, `user_id`),
    KEY `idx_help_id` (`help_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='求助收藏记录';
