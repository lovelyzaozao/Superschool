-- 若已存在 activity 表，执行此脚本修改 image_url 列以支持 base64 存储
USE superschool4;
ALTER TABLE `activity` MODIFY COLUMN `image_url` LONGTEXT COMMENT '活动图片(base64 data URI)';
