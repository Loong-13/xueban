# Spring Boot 后端模块化单体设计

后端使用一个 Spring Boot 3 项目，不拆 Java 微服务。模块按业务边界拆包，所有模块共享同一个 MySQL、Redis、MinIO 基础设施。

## 推荐目录

```text
server/
├── pom.xml
├── src/main/java/com/xueban/server/
│   ├── XuebanApplication.java
│   ├── common/
│   │   ├── config/
│   │   ├── exception/
│   │   ├── result/
│   │   ├── security/
│   │   ├── validation/
│   │   └── web/
│   ├── infra/
│   │   ├── mybatis/
│   │   ├── redis/
│   │   ├── minio/
│   │   └── websocket/
│   └── module/
│       ├── system/
│       │   ├── controller/
│       │   ├── service/
│       │   ├── mapper/
│       │   ├── entity/
│       │   ├── dto/
│       │   └── vo/
│       ├── course/
│       ├── knowledge/
│       ├── resource/
│       ├── learning/
│       ├── exam/
│       ├── qa/
│       ├── analytics/
│       └── ai/
└── src/main/resources/
    ├── application.yml
    ├── application-dev.yml
    ├── mapper/
    └── db/
```

每个业务模块内部保持同一层次：

```text
controller -> service -> mapper -> entity
dto        请求对象
vo         响应对象
convert    Entity/DTO/VO 转换
```

## 模块职责

| 模块 | 负责内容 | 主要表 |
|---|---|---|
| `system` | 登录、JWT、RBAC、用户、角色 | `sys_user`, `sys_role`, `sys_user_role` |
| `course` | 课程、章节 | `course`, `chapter` |
| `knowledge` | 知识点树、知识点关系、图谱展示数据 | `knowledge_node`, `knowledge_relation` |
| `resource` | 资源元数据、MinIO 上传下载、资源和知识点关联 | `course_resource`, `resource_knowledge` |
| `learning` | 学习路径、学习进度、学习记录 | `learning_path`, `learning_path_node`, `student_learning_progress`, `learning_record` |
| `exam` | 题库、选项、组卷、考试、答题、错题 | `question`, `question_option`, `exam`, `student_exam`, `student_answer`, `student_wrong_question` |
| `qa` | AI 无法解决后的教师/同学人工答疑 | `qa_ticket`, `qa_message` |
| `analytics` | 行为日志、知识点掌握度、学情报告 | `student_behavior_log`, `student_knowledge_mastery`, `student_learning_report` |
| `ai` | 调用 Python FastAPI，不保存 AI 算法实现 | `ai_conversation`, `ai_message` |

## 关键设计规则

1. Java 是业务事实来源。学生学习、答题、错题、学情报告最终都落 MySQL。
2. Python 不直接写 MySQL。Python 只返回结构化结果，由 Java 校验后保存。
3. 前端只调用 Java。AI 流式问答也先进入 Java WebSocket，再由 Java 转发到 Python。
4. 第一版用规则算法计算掌握度，大模型负责解释、总结、建议，不直接替代核心评分规则。
5. 文件上传先到 Java，再写 MinIO。需要进入 RAG 的文档由 Java 通知 Python 解析和向量化。

## Java 模块调用关系

```text
system
  |
  +-- 为所有模块提供当前用户、权限、角色判断

course -> knowledge -> resource
   |          |           |
   +----------+-----------+
              |
           learning
              |
            exam
              |
          analytics
              |
              +-- ai
              +-- qa
```

`ai` 模块是一个适配层，建议包含：

```text
module/ai/
├── client/
│   ├── AiChatClient.java
│   ├── AiQuestionClient.java
│   └── AiAnalyticsClient.java
├── controller/
│   ├── AiChatController.java
│   └── AiConversationController.java
├── service/
│   ├── AiChatService.java
│   └── AiEscalationService.java
├── entity/
│   ├── AiConversation.java
│   └── AiMessage.java
├── dto/
└── vo/
```

这样 AI 服务将来换 LangGraph 实现、换模型、换向量库时，Java 业务模块不需要大改。

