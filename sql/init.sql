-- MySQL 容器首次启动时自动执行（仅当数据目录为空时执行一次）
CREATE DATABASE IF NOT EXISTS `practice` DEFAULT CHARACTER SET utf8mb4;
USE `practice`;

CREATE TABLE IF NOT EXISTS `user` (
  `id`         bigint      NOT NULL AUTO_INCREMENT,
  `username`   varchar(50) NOT NULL,
  `password`   varchar(100) NOT NULL COMMENT 'BCrypt 哈希，不存明文',
  `nickname`   varchar(50) DEFAULT NULL,
  `openid`     varchar(100) DEFAULT NULL COMMENT '微信 openid，微信登录用户自动写入',
  `created_at` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `uk_openid` (`openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `note` (
  `id`         bigint       NOT NULL AUTO_INCREMENT,
  `user_id`    bigint       NOT NULL COMMENT '所属用户，逻辑关联 user.id',
  `title`      varchar(100) NOT NULL,
  `content`    varchar(1000) DEFAULT NULL,
  `created_at` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 演示账号 demo / demo2，密码均为 123456（BCrypt 哈希）
INSERT INTO `user` (`username`, `password`, `nickname`) VALUES
('demo',  '$2a$10$d/yXK7g5fDeN.aRhkv5Q6uD3SukqT5l35xSOBV8ZdwFO7xiAHfDPG', '演示用户'),
('demo2', '$2a$10$d/yXK7g5fDeN.aRhkv5Q6uD3SukqT5l35xSOBV8ZdwFO7xiAHfDPG', '演示用户2');

INSERT INTO `note` (`user_id`, `title`, `content`) VALUES
(1, 'Java 入门', '变量和注释'),
(1, 'Spring Boot 4 入门', '开发 Web 接口'),
(1, 'MySQL 建表', '主键与自增');
