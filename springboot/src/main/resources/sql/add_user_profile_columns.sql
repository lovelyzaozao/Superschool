-- 用户表增加头像、个性签名字段（后端启动报 Unknown column 'avatar' 时执行本脚本）
USE superschool4;

ALTER TABLE `user`
  ADD COLUMN `avatar` LONGTEXT COMMENT '头像(base64 data URI)',
  ADD COLUMN `signature` VARCHAR(500) DEFAULT '' COMMENT '个性签名';
