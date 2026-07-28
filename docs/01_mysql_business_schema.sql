-- MySQL 8.x business schema for the intelligent OS learning partner platform.
-- Java Spring Boot owns these tables. Python AI service should not write them directly.

CREATE DATABASE IF NOT EXISTS os_learning_partner
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE os_learning_partner;

SET NAMES utf8mb4;

DROP TABLE IF EXISTS student_learning_report;
DROP TABLE IF EXISTS student_behavior_log;
DROP TABLE IF EXISTS qa_message;
DROP TABLE IF EXISTS qa_ticket;
DROP TABLE IF EXISTS ai_message;
DROP TABLE IF EXISTS ai_conversation;
DROP TABLE IF EXISTS student_knowledge_mastery;
DROP TABLE IF EXISTS student_wrong_question;
DROP TABLE IF EXISTS student_answer;
DROP TABLE IF EXISTS student_exam;
DROP TABLE IF EXISTS exam_question;
DROP TABLE IF EXISTS exam;
DROP TABLE IF EXISTS question_knowledge;
DROP TABLE IF EXISTS question_option;
DROP TABLE IF EXISTS question;
DROP TABLE IF EXISTS learning_record;
DROP TABLE IF EXISTS student_learning_progress;
DROP TABLE IF EXISTS learning_path_node;
DROP TABLE IF EXISTS learning_path;
DROP TABLE IF EXISTS resource_knowledge;
DROP TABLE IF EXISTS course_resource;
DROP TABLE IF EXISTS knowledge_relation;
DROP TABLE IF EXISTS knowledge_node;
DROP TABLE IF EXISTS chapter;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS sys_user_role;
DROP TABLE IF EXISTS sys_role;
DROP TABLE IF EXISTS sys_user;

CREATE TABLE sys_user (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(64) NOT NULL COMMENT '登录用户名',
  password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
  real_name VARCHAR(64) DEFAULT NULL COMMENT '真实姓名',
  nickname VARCHAR(64) DEFAULT NULL COMMENT '昵称',
  avatar_url VARCHAR(512) DEFAULT NULL COMMENT '头像URL',
  email VARCHAR(128) DEFAULT NULL COMMENT '邮箱',
  phone VARCHAR(32) DEFAULT NULL COMMENT '手机号',
  user_type VARCHAR(32) NOT NULL COMMENT 'STUDENT/TEACHER/ADMIN',
  student_no VARCHAR(64) DEFAULT NULL COMMENT '学号',
  teacher_no VARCHAR(64) DEFAULT NULL COMMENT '教师编号',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0禁用',
  last_login_time DATETIME DEFAULT NULL COMMENT '最后登录时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_sys_user_username (username),
  KEY idx_sys_user_user_type (user_type),
  KEY idx_sys_user_student_no (student_no),
  KEY idx_sys_user_teacher_no (teacher_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统用户';

CREATE TABLE sys_role (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  role_code VARCHAR(64) NOT NULL COMMENT 'STUDENT/TEACHER/ADMIN',
  role_name VARCHAR(64) NOT NULL COMMENT '角色名称',
  description VARCHAR(255) DEFAULT NULL COMMENT '角色说明',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0禁用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_sys_role_code (role_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统角色';

CREATE TABLE sys_user_role (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  role_id BIGINT UNSIGNED NOT NULL COMMENT '角色ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_role (user_id, role_id),
  KEY idx_user_role_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联';

CREATE TABLE course (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '课程ID',
  course_code VARCHAR(64) NOT NULL COMMENT '课程编码',
  title VARCHAR(128) NOT NULL COMMENT '课程名称',
  description TEXT DEFAULT NULL COMMENT '课程介绍',
  cover_url VARCHAR(512) DEFAULT NULL COMMENT '封面URL',
  teacher_id BIGINT UNSIGNED DEFAULT NULL COMMENT '主讲教师ID',
  credit DECIMAL(4,1) DEFAULT NULL COMMENT '学分',
  status VARCHAR(32) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_course_code (course_code),
  KEY idx_course_teacher_id (teacher_id),
  KEY idx_course_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程';

CREATE TABLE chapter (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '章节ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  parent_id BIGINT UNSIGNED DEFAULT NULL COMMENT '父章节ID',
  title VARCHAR(128) NOT NULL COMMENT '章节标题',
  summary TEXT DEFAULT NULL COMMENT '章节摘要',
  sort_no INT NOT NULL DEFAULT 0 COMMENT '排序',
  status VARCHAR(32) NOT NULL DEFAULT 'PUBLISHED' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_chapter_course_parent (course_id, parent_id),
  KEY idx_chapter_sort (course_id, sort_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程章节';

CREATE TABLE knowledge_node (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '知识点ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '所属章节ID',
  parent_id BIGINT UNSIGNED DEFAULT NULL COMMENT '父知识点ID',
  name VARCHAR(128) NOT NULL COMMENT '知识点名称',
  code VARCHAR(64) DEFAULT NULL COMMENT '知识点编码',
  description TEXT DEFAULT NULL COMMENT '知识点说明',
  difficulty_level TINYINT NOT NULL DEFAULT 1 COMMENT '难度1-5',
  importance_level TINYINT NOT NULL DEFAULT 1 COMMENT '重要度1-5',
  sort_no INT NOT NULL DEFAULT 0 COMMENT '排序',
  status VARCHAR(32) NOT NULL DEFAULT 'PUBLISHED' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_knowledge_course_parent (course_id, parent_id),
  KEY idx_knowledge_chapter_id (chapter_id),
  KEY idx_knowledge_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点节点';

CREATE TABLE knowledge_relation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '知识点关系ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  source_node_id BIGINT UNSIGNED NOT NULL COMMENT '源知识点ID',
  target_node_id BIGINT UNSIGNED NOT NULL COMMENT '目标知识点ID',
  relation_type VARCHAR(32) NOT NULL COMMENT 'PREREQUISITE/RELATED/PARENT_CHILD',
  description VARCHAR(255) DEFAULT NULL COMMENT '关系说明',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_knowledge_relation (source_node_id, target_node_id, relation_type),
  KEY idx_knowledge_relation_course (course_id),
  KEY idx_knowledge_relation_target (target_node_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点关系';

CREATE TABLE course_resource (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '资源ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '章节ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '主关联知识点ID',
  uploader_id BIGINT UNSIGNED DEFAULT NULL COMMENT '上传者ID',
  name VARCHAR(255) NOT NULL COMMENT '资源名称',
  resource_type VARCHAR(32) NOT NULL COMMENT 'VIDEO/PDF/PPT/DOC/IMAGE/LINK',
  bucket VARCHAR(128) DEFAULT NULL COMMENT 'MinIO bucket',
  object_key VARCHAR(512) DEFAULT NULL COMMENT 'MinIO object key',
  url VARCHAR(1024) DEFAULT NULL COMMENT '访问URL或外链',
  mime_type VARCHAR(128) DEFAULT NULL COMMENT 'MIME类型',
  file_size BIGINT UNSIGNED DEFAULT NULL COMMENT '文件大小',
  duration_seconds INT DEFAULT NULL COMMENT '视频/音频时长',
  status VARCHAR(32) NOT NULL DEFAULT 'PUBLISHED' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_resource_course (course_id),
  KEY idx_resource_chapter (chapter_id),
  KEY idx_resource_knowledge (knowledge_id),
  KEY idx_resource_type (resource_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程资源';

CREATE TABLE resource_knowledge (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  resource_id BIGINT UNSIGNED NOT NULL COMMENT '资源ID',
  knowledge_id BIGINT UNSIGNED NOT NULL COMMENT '知识点ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_resource_knowledge (resource_id, knowledge_id),
  KEY idx_resource_knowledge_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='资源与知识点多对多关联';

CREATE TABLE learning_path (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学习路径ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  name VARCHAR(128) NOT NULL COMMENT '路径名称',
  description TEXT DEFAULT NULL COMMENT '路径说明',
  target_level VARCHAR(32) NOT NULL DEFAULT 'BEGINNER' COMMENT 'BEGINNER/NORMAL/ADVANCED',
  status VARCHAR(32) NOT NULL DEFAULT 'PUBLISHED' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_learning_path_course (course_id),
  KEY idx_learning_path_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习路径';

CREATE TABLE learning_path_node (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '路径节点ID',
  path_id BIGINT UNSIGNED NOT NULL COMMENT '学习路径ID',
  title VARCHAR(128) NOT NULL COMMENT '节点标题',
  node_type VARCHAR(32) NOT NULL COMMENT 'CHAPTER/KNOWLEDGE/RESOURCE/EXAM',
  target_id BIGINT UNSIGNED NOT NULL COMMENT '节点对应业务ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联知识点ID',
  required TINYINT NOT NULL DEFAULT 1 COMMENT '是否必修',
  estimated_minutes INT DEFAULT NULL COMMENT '预计学习分钟数',
  sort_no INT NOT NULL DEFAULT 0 COMMENT '排序',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_path_node_path (path_id, sort_no),
  KEY idx_path_node_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习路径节点';

CREATE TABLE student_learning_progress (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学习进度ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  path_id BIGINT UNSIGNED DEFAULT NULL COMMENT '学习路径ID',
  path_node_id BIGINT UNSIGNED DEFAULT NULL COMMENT '学习路径节点ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '章节ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '知识点ID',
  progress_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '学习进度0-100',
  mastery_score DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '掌握度0-100',
  status VARCHAR(32) NOT NULL DEFAULT 'NOT_STARTED' COMMENT 'NOT_STARTED/LEARNING/COMPLETED',
  last_study_time DATETIME DEFAULT NULL COMMENT '最后学习时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_student_progress_student_course (student_id, course_id),
  KEY idx_student_progress_knowledge (knowledge_id),
  KEY idx_student_progress_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生学习进度';

CREATE TABLE learning_record (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学习记录ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '章节ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '知识点ID',
  resource_id BIGINT UNSIGNED DEFAULT NULL COMMENT '资源ID',
  action_type VARCHAR(32) NOT NULL COMMENT 'VIEW/PLAY/FINISH/PAUSE',
  duration_seconds INT NOT NULL DEFAULT 0 COMMENT '本次学习时长',
  progress_percent DECIMAL(5,2) DEFAULT NULL COMMENT '资源观看/学习进度',
  completed TINYINT NOT NULL DEFAULT 0 COMMENT '是否完成',
  client_time DATETIME DEFAULT NULL COMMENT '客户端发生时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_learning_record_student_course (student_id, course_id),
  KEY idx_learning_record_knowledge (knowledge_id),
  KEY idx_learning_record_resource (resource_id),
  KEY idx_learning_record_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习行为记录';

CREATE TABLE question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '题目ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '章节ID',
  creator_id BIGINT UNSIGNED DEFAULT NULL COMMENT '创建者ID',
  question_type VARCHAR(32) NOT NULL COMMENT 'SINGLE/MULTIPLE/JUDGE/SHORT',
  stem TEXT NOT NULL COMMENT '题干',
  answer_text TEXT DEFAULT NULL COMMENT '标准答案，客观题也可冗余保存',
  analysis TEXT DEFAULT NULL COMMENT '解析',
  difficulty_level TINYINT NOT NULL DEFAULT 1 COMMENT '难度1-5',
  source VARCHAR(32) NOT NULL DEFAULT 'MANUAL' COMMENT 'MANUAL/AI/IMPORT',
  status VARCHAR(32) NOT NULL DEFAULT 'PUBLISHED' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_question_course (course_id),
  KEY idx_question_chapter (chapter_id),
  KEY idx_question_type (question_type),
  KEY idx_question_source (source)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题库题目';

CREATE TABLE question_option (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '选项ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  option_key VARCHAR(8) NOT NULL COMMENT 'A/B/C/D',
  content TEXT NOT NULL COMMENT '选项内容',
  is_correct TINYINT NOT NULL DEFAULT 0 COMMENT '是否正确选项',
  sort_no INT NOT NULL DEFAULT 0 COMMENT '排序',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_question_option (question_id, option_key),
  KEY idx_option_question (question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目选项';

CREATE TABLE question_knowledge (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  knowledge_id BIGINT UNSIGNED NOT NULL COMMENT '知识点ID',
  weight DECIMAL(5,2) NOT NULL DEFAULT 1.00 COMMENT '知识点权重',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_question_knowledge (question_id, knowledge_id),
  KEY idx_question_knowledge_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目知识点关联';

CREATE TABLE exam (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '考试ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  creator_id BIGINT UNSIGNED DEFAULT NULL COMMENT '创建教师ID',
  title VARCHAR(128) NOT NULL COMMENT '考试标题',
  exam_type VARCHAR(32) NOT NULL COMMENT 'KNOWLEDGE/CHAPTER/COURSE/MOCK',
  description TEXT DEFAULT NULL COMMENT '考试说明',
  total_score DECIMAL(6,2) NOT NULL DEFAULT 100.00 COMMENT '总分',
  pass_score DECIMAL(6,2) NOT NULL DEFAULT 60.00 COMMENT '及格分',
  duration_minutes INT DEFAULT NULL COMMENT '考试时长',
  start_time DATETIME DEFAULT NULL COMMENT '开始时间',
  end_time DATETIME DEFAULT NULL COMMENT '结束时间',
  status VARCHAR(32) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT/PUBLISHED/ARCHIVED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_exam_course (course_id),
  KEY idx_exam_type_status (exam_type, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试/测试';

CREATE TABLE exam_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  exam_id BIGINT UNSIGNED NOT NULL COMMENT '考试ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  score DECIMAL(6,2) NOT NULL DEFAULT 1.00 COMMENT '题目分值',
  sort_no INT NOT NULL DEFAULT 0 COMMENT '排序',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_exam_question (exam_id, question_id),
  KEY idx_exam_question_question (question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试题目关联';

CREATE TABLE student_exam (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学生考试记录ID',
  exam_id BIGINT UNSIGNED NOT NULL COMMENT '考试ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  status VARCHAR(32) NOT NULL DEFAULT 'IN_PROGRESS' COMMENT 'IN_PROGRESS/SUBMITTED/GRADED',
  score DECIMAL(6,2) DEFAULT NULL COMMENT '得分',
  correct_count INT NOT NULL DEFAULT 0 COMMENT '正确题数',
  wrong_count INT NOT NULL DEFAULT 0 COMMENT '错误题数',
  start_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  submit_time DATETIME DEFAULT NULL COMMENT '提交时间',
  duration_seconds INT DEFAULT NULL COMMENT '用时',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_student_exam_student (student_id),
  KEY idx_student_exam_exam (exam_id),
  KEY idx_student_exam_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生考试记录';

CREATE TABLE student_answer (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学生答案ID',
  student_exam_id BIGINT UNSIGNED NOT NULL COMMENT '学生考试记录ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  answer_text TEXT DEFAULT NULL COMMENT '学生答案',
  is_correct TINYINT DEFAULT NULL COMMENT '是否正确',
  score DECIMAL(6,2) DEFAULT NULL COMMENT '得分',
  teacher_comment TEXT DEFAULT NULL COMMENT '教师评语',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_student_answer (student_exam_id, question_id),
  KEY idx_student_answer_question (question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生答题记录';

CREATE TABLE student_wrong_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '错题ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '主要薄弱知识点ID',
  wrong_count INT NOT NULL DEFAULT 1 COMMENT '错误次数',
  resolved TINYINT NOT NULL DEFAULT 0 COMMENT '是否已掌握/移出错题',
  last_wrong_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近错误时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_student_wrong_question (student_id, question_id),
  KEY idx_wrong_student_course (student_id, course_id),
  KEY idx_wrong_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生错题本';

CREATE TABLE student_knowledge_mastery (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '知识点掌握度ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  knowledge_id BIGINT UNSIGNED NOT NULL COMMENT '知识点ID',
  mastery_score DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '掌握度0-100',
  correct_rate DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '答题正确率0-100',
  learning_progress DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '学习完成度0-100',
  wrong_count INT NOT NULL DEFAULT 0 COMMENT '错题次数',
  ai_chat_count INT NOT NULL DEFAULT 0 COMMENT 'AI问答次数',
  last_calculated_time DATETIME DEFAULT NULL COMMENT '最近计算时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_student_knowledge_mastery (student_id, course_id, knowledge_id),
  KEY idx_mastery_course_knowledge (course_id, knowledge_id),
  KEY idx_mastery_score (mastery_score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生知识点掌握度';

CREATE TABLE ai_conversation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'AI会话ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED DEFAULT NULL COMMENT '课程ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '关联知识点ID',
  title VARCHAR(255) DEFAULT NULL COMMENT '会话标题',
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE/CLOSED/ESCALATED',
  resolved TINYINT NOT NULL DEFAULT 0 COMMENT '学生是否认为已解决',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_ai_conversation_student (student_id),
  KEY idx_ai_conversation_course (course_id),
  KEY idx_ai_conversation_knowledge (knowledge_id),
  KEY idx_ai_conversation_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI学伴会话';

CREATE TABLE ai_message (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'AI消息ID',
  conversation_id BIGINT UNSIGNED NOT NULL COMMENT '会话ID',
  sender VARCHAR(32) NOT NULL COMMENT 'USER/AI/SYSTEM',
  content MEDIUMTEXT NOT NULL COMMENT '消息内容',
  intent VARCHAR(64) DEFAULT NULL COMMENT 'AI识别意图',
  confidence DECIMAL(5,4) DEFAULT NULL COMMENT '置信度',
  retrieved_context_json JSON DEFAULT NULL COMMENT 'RAG引用上下文摘要',
  token_count INT DEFAULT NULL COMMENT 'Token数量',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ai_message_conversation (conversation_id),
  KEY idx_ai_message_sender (sender),
  KEY idx_ai_message_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI学伴消息';

CREATE TABLE qa_ticket (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '答疑工单ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '提问学生ID',
  course_id BIGINT UNSIGNED DEFAULT NULL COMMENT '课程ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '知识点ID',
  ai_conversation_id BIGINT UNSIGNED DEFAULT NULL COMMENT '来源AI会话ID',
  title VARCHAR(255) NOT NULL COMMENT '问题标题',
  description TEXT DEFAULT NULL COMMENT '问题描述',
  target_type VARCHAR(32) NOT NULL DEFAULT 'TEACHER' COMMENT 'TEACHER/PEER',
  assignee_id BIGINT UNSIGNED DEFAULT NULL COMMENT '指派教师/同学ID',
  priority VARCHAR(32) NOT NULL DEFAULT 'NORMAL' COMMENT 'LOW/NORMAL/HIGH',
  status VARCHAR(32) NOT NULL DEFAULT 'OPEN' COMMENT 'OPEN/ANSWERED/RESOLVED/CLOSED',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_qa_ticket_student (student_id),
  KEY idx_qa_ticket_assignee (assignee_id),
  KEY idx_qa_ticket_course_status (course_id, status),
  KEY idx_qa_ticket_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='人工答疑工单';

CREATE TABLE qa_message (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '答疑消息ID',
  ticket_id BIGINT UNSIGNED NOT NULL COMMENT '工单ID',
  sender_id BIGINT UNSIGNED NOT NULL COMMENT '发送者ID',
  sender_type VARCHAR(32) NOT NULL COMMENT 'STUDENT/TEACHER/ADMIN',
  content TEXT NOT NULL COMMENT '消息内容',
  message_type VARCHAR(32) NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT/IMAGE/FILE',
  attachment_resource_id BIGINT UNSIGNED DEFAULT NULL COMMENT '附件资源ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_qa_message_ticket (ticket_id),
  KEY idx_qa_message_sender (sender_id),
  KEY idx_qa_message_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='人工答疑消息';

CREATE TABLE student_behavior_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '行为日志ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED DEFAULT NULL COMMENT '课程ID',
  chapter_id BIGINT UNSIGNED DEFAULT NULL COMMENT '章节ID',
  knowledge_id BIGINT UNSIGNED DEFAULT NULL COMMENT '知识点ID',
  resource_id BIGINT UNSIGNED DEFAULT NULL COMMENT '资源ID',
  question_id BIGINT UNSIGNED DEFAULT NULL COMMENT '题目ID',
  behavior_type VARCHAR(64) NOT NULL COMMENT 'LOGIN/VIDEO_VIEW/RESOURCE_VIEW/QUESTION_ANSWER/AI_CHAT/KNOWLEDGE_VIEW',
  duration_seconds INT DEFAULT NULL COMMENT '持续时长',
  payload JSON DEFAULT NULL COMMENT '行为扩展数据',
  client_time DATETIME DEFAULT NULL COMMENT '客户端发生时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_behavior_student_course (student_id, course_id),
  KEY idx_behavior_type_time (behavior_type, create_time),
  KEY idx_behavior_knowledge (knowledge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生行为日志';

CREATE TABLE student_learning_report (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '学情报告ID',
  student_id BIGINT UNSIGNED NOT NULL COMMENT '学生ID',
  course_id BIGINT UNSIGNED NOT NULL COMMENT '课程ID',
  report_type VARCHAR(32) NOT NULL COMMENT 'WEEKLY/AI_DIAGNOSIS/TEACHER_VIEW',
  summary TEXT NOT NULL COMMENT '总体分析',
  strengths JSON DEFAULT NULL COMMENT '优势知识点',
  weaknesses JSON DEFAULT NULL COMMENT '薄弱知识点',
  suggestions JSON DEFAULT NULL COMMENT '学习建议',
  source_snapshot JSON DEFAULT NULL COMMENT '生成报告时的数据快照',
  generated_by VARCHAR(32) NOT NULL DEFAULT 'AI' COMMENT 'AI/RULE/TEACHER',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_report_student_course (student_id, course_id),
  KEY idx_report_type_time (report_type, create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生学情报告';

