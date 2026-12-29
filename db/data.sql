-- =============================================
-- AI学习助手与错题分析系统 初始化数据脚本
-- 数据库: dm_study
-- 版本: V1.1
-- 日期: 2026-12-29
-- 主要变更:
--   V1.0 2026-12-02 写入测试用户、10道题目和5条错题。
--   V1.1 2026-12-29 用户插入语句增加 salt 字段；
--                 种子账号继续使用课程演示固定盐，保证 123456 可登录。
-- 执行顺序: 必须先执行 schema.sql。
-- =============================================

USE `dm_study`;

-- =============================================
-- 测试数据
-- =============================================

-- 用户数据（密码为 123456 经 SHA-256 + 固定演示盐计算后的哈希，见后端 com.dm.util.PasswordUtils）
INSERT INTO `user` (username, password, salt, nickname, role) VALUES
('admin', '0d07a516d9830c755c8807423e4914462db781671695dd312b3f6cabeb745434', 'dm#study#2026', '管理员', 2),
('student', '0d07a516d9830c755c8807423e4914462db781671695dd312b3f6cabeb745434', 'dm#study#2026', '小明', 1);

-- 题库数据
INSERT INTO `question` (subject, type, content, option_a, option_b, option_c, option_d, answer, analysis, knowledge_point, difficulty) VALUES
('Java', '单选', '下列哪个不是Java的基本数据类型？', 'int', 'String', 'double', 'char', 'B', 'String是引用数据类型，不是基本数据类型。Java的基本数据类型有8种：byte、short、int、long、float、double、char、boolean。', '基本数据类型', 2),
('Java', '单选', 'Java中，以下哪个关键字用于继承？', 'implements', 'extends', 'override', 'super', 'B', 'Java中类使用extends关键字实现继承，接口使用implements关键字实现。', '类继承', 1),
('Java', '单选', 'String s = new String("abc"); 创建了几个对象？', '1个', '2个', '3个', '4个', 'B', '如果字符串常量池中没有"abc"，则创建2个对象（常量池一个，堆中一个）；如果已有则创建1个。通常面试题答案为2个。', 'String对象', 3),
('计算机网络', '单选', 'HTTP协议默认端口号是？', '21', '23', '80', '443', 'C', 'HTTP默认端口80，HTTPS默认端口443，FTP默认21，Telnet默认23。', '网络端口', 1),
('计算机网络', '单选', 'OSI参考模型共分为几层？', '5层', '6层', '7层', '8层', 'C', 'OSI七层模型：物理层、数据链路层、网络层、传输层、会话层、表示层、应用层。', 'OSI模型', 2),
('数据结构', '单选', '栈的特点是？', '先进先出', '后进先出', '只能插入不能删除', '随机存取', 'B', '栈是后进先出(LIFO)的线性表，队列是先进先出(FIFO)。', '栈结构', 1),
('数据结构', '单选', '二分查找的时间复杂度是？', 'O(n)', 'O(n²)', 'O(log n)', 'O(1)', 'C', '二分查找每次将查找范围缩小一半，时间复杂度为O(log n)。', '查找算法', 2),
('数学', '单选', '函数f(x)=x²的导数是？', 'x', '2x', 'x²', '2', 'B', '根据求导公式，x^n的导数为n*x^(n-1)，所以x²的导数为2x。', '导数', 2),
('英语', '单选', '"She ___ to school every day." 填入正确的动词形式', 'go', 'goes', 'going', 'went', 'B', '第三人称单数一般现在时，动词要加es，go的第三人称单数是goes。', '一般现在时', 1),
('Java', '多选', '下列哪些是Java的集合类？', 'ArrayList', 'HashMap', 'String', 'HashSet', 'ABD', 'String是字符串类，不属于集合框架。ArrayList是List实现，HashMap是Map实现，HashSet是Set实现。', '集合框架', 2);

-- 错题数据
INSERT INTO `wrong_question` (user_id, question_id, user_answer, wrong_reason, mastered) VALUES
(2, 1, 'D', '混淆了基本数据类型和引用数据类型', 0),
(2, 3, 'A', '不了解String对象创建机制', 0),
(2, 5, 'B', '记错了OSI模型层数', 1),
(2, 7, 'A', '时间复杂度计算不熟练', 0),
(2, 10, 'ABC', '漏选了HashSet', 1);
