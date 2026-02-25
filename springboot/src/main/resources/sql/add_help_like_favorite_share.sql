-- 为 help 表增加点赞、收藏、转发数量字段
USE superschool4;

ALTER TABLE `help`
    ADD COLUMN `like_count` BIGINT NOT NULL DEFAULT 0 COMMENT '点赞数',
    ADD COLUMN `favorite_count` BIGINT NOT NULL DEFAULT 0 COMMENT '收藏数',
    ADD COLUMN `share_count` BIGINT NOT NULL DEFAULT 0 COMMENT '转发数';
