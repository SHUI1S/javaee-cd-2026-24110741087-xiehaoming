-- =============================================
-- AI学习助手与错题分析系统 建库建表脚本
-- 数据库: dm_study
-- 版本: V1.2
-- 日期: 2026-12-30
-- 主要变更:
--   V1.0 2026-12-02 建立 user/question/wrong_question 三张表和外键。
--   V1.1 2026-12-29 user 表新增 salt 字段，用于保存用户独立密码盐；
--                 种子账号使用固定演示盐，新注册用户使用随机盐。
--   V1.2 2026-12-30 新增 v_wrong_question_analysis 错题分析聚合视图。
-- 执行顺序: 先执行本脚本，再执行 data.sql。
-- 说明: 本脚本可重复执行；执行前会按子表到父表顺序删除旧表。
-- =============================================

CREATE DATABASE IF NOT EXISTS dm_study DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE dm_study;

-- 关闭外键约束检查，保证脚本可重复执行（先删被引用的父表会被外键拦住）
SET FOREIGN_KEY_CHECKS = 0;

-- 视图依赖错题表和题库表，先删除视图，再按子表到父表顺序删表
DROP VIEW IF EXISTS `v_wrong_question_analysis`;
DROP TABLE IF EXISTS `wrong_question`;
DROP TABLE IF EXISTS `question`;
DROP TABLE IF EXISTS `user`;

-- ----------------------------
-- 用户表
-- ----------------------------
CREATE TABLE `user` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
  `password` VARCHAR(100) NOT NULL COMMENT '密码哈希',
  `salt` VARCHAR(64) NOT NULL DEFAULT '' COMMENT '密码独立盐值；种子账号使用固定演示盐，新注册用户使用随机盐',
  `nickname` VARCHAR(50) COMMENT '昵称',
  `role` TINYINT DEFAULT 1 COMMENT '角色: 1-学生 2-管理员',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ----------------------------
-- 题库表
-- ----------------------------
CREATE TABLE `question` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '题目ID',
  `subject` VARCHAR(50) NOT NULL COMMENT '学科: 数学/英语/Java/计算机网络等',
  `type` VARCHAR(20) NOT NULL COMMENT '题型: 单选/多选/判断/简答',
  `content` TEXT NOT NULL COMMENT '题目内容',
  `option_a` VARCHAR(500) COMMENT '选项A',
  `option_b` VARCHAR(500) COMMENT '选项B',
  `option_c` VARCHAR(500) COMMENT '选项C',
  `option_d` VARCHAR(500) COMMENT '选项D',
  `answer` VARCHAR(200) NOT NULL COMMENT '正确答案',
  `analysis` TEXT COMMENT '答案解析',
  `knowledge_point` VARCHAR(100) COMMENT '知识点',
  `difficulty` TINYINT DEFAULT 3 COMMENT '难度: 1-简单 2-中等 3-困难',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题库表';

-- ----------------------------
-- 错题表
-- ----------------------------
CREATE TABLE `wrong_question` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '错题ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `question_id` INT NOT NULL COMMENT '题目ID',
  `user_answer` VARCHAR(200) COMMENT '用户答案',
  `wrong_reason` VARCHAR(500) COMMENT '错误原因',
  `mastered` TINYINT DEFAULT 0 COMMENT '是否已掌握: 0-未掌握 1-已掌握',
  `wrong_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '做错时间',
  FOREIGN KEY (user_id) REFERENCES `user`(id),
  FOREIGN KEY (question_id) REFERENCES question(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='错题表';

-- 恢复外键约束检查
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------
-- 错题分析聚合视图
-- 说明：按用户、学科、题型、知识点汇总错题数量、掌握数量和最近错误时间。
-- 应用当前仍通过 MyBatis 动态 SQL 支持筛选和分页；该视图用于数据库侧统计、核查和后续报表扩展。
-- ----------------------------
CREATE OR REPLACE VIEW `v_wrong_question_analysis` AS
SELECT
    w.`user_id`,
    q.`subject`,
    q.`type`,
    q.`knowledge_point`,
    COUNT(*) AS `wrong_count`,
    SUM(CASE WHEN w.`mastered` = 1 THEN 1 ELSE 0 END) AS `mastered_count`,
    SUM(CASE WHEN w.`mastered` = 0 THEN 1 ELSE 0 END) AS `unmastered_count`,
    MAX(w.`wrong_time`) AS `last_wrong_time`
FROM `wrong_question` w
INNER JOIN `question` q ON w.`question_id` = q.`id`
GROUP BY w.`user_id`, q.`subject`, q.`type`, q.`knowledge_point`;
