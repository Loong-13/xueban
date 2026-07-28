# 接口边界设计

接口分两层：

1. 前端 Vue 只调用 Java Spring Boot。
2. Java Spring Boot 调用 Python FastAPI AI 服务。

这样可以让认证、权限、审计、业务落库都集中在 Java，避免浏览器直接暴露 AI 服务。

## 前端 -> Java API

统一前缀建议：`/api`

| 模块 | 方法与路径 | 说明 |
|---|---|---|
| 认证 | `POST /api/auth/login` | 学生/教师/管理员登录 |
| 认证 | `GET /api/auth/me` | 获取当前用户 |
| 用户 | `GET /api/users` | 教师/管理员查询学生 |
| 用户 | `POST /api/users` | 新增学生/教师 |
| 课程 | `GET /api/courses` | 课程列表 |
| 课程 | `POST /api/courses` | 教师创建课程 |
| 章节 | `GET /api/courses/{courseId}/chapters` | 章节树 |
| 知识图谱 | `GET /api/courses/{courseId}/knowledge-graph` | 图谱节点与边 |
| 知识点 | `GET /api/knowledge/{knowledgeId}` | 知识点详情 |
| 资源 | `POST /api/resources/upload` | 上传资源到 MinIO |
| 资源 | `GET /api/resources/{resourceId}` | 资源详情 |
| 学习 | `GET /api/learning/paths?courseId={courseId}` | 学习路径 |
| 学习 | `POST /api/learning/records` | 上报学习行为 |
| 学习 | `GET /api/learning/progress?courseId={courseId}` | 我的学习进度 |
| 题库 | `GET /api/questions` | 题库查询 |
| 考试 | `POST /api/exams/{examId}/start` | 开始考试 |
| 考试 | `POST /api/student-exams/{studentExamId}/submit` | 提交答案 |
| 错题 | `GET /api/wrong-questions` | 我的错题本 |
| AI 学伴 | `POST /api/ai/conversations` | 创建会话 |
| AI 学伴 | `GET /api/ai/conversations/{id}/messages` | 会话消息 |
| AI 学伴 | `WS /api/ws/ai-chat` | AI 流式问答 |
| 答疑 | `POST /api/qa/tickets` | 创建人工答疑工单 |
| 答疑 | `GET /api/qa/tickets` | 答疑工单列表 |
| 学情 | `GET /api/analytics/me?courseId={courseId}` | 学生个人学情 |
| 学情 | `GET /api/teacher/analytics/students` | 教师查看学生学情 |

## Java -> Python AI API

统一前缀建议：`/api/v1`

| 能力 | 方法与路径 | 调用方 |
|---|---|---|
| 学伴问答 | `POST /api/v1/chat` | Java `AiChatClient` |
| 流式学伴问答 | `POST /api/v1/chat/stream` | Java WebSocket 转发层 |
| RAG 文档入库 | `POST /api/v1/rag/documents/ingest` | Java 资源模块 |
| RAG 文档状态 | `GET /api/v1/rag/documents/{documentId}` | Java 资源模块 |
| 自动出题 | `POST /api/v1/questions/generate` | Java 题库模块 |
| 学情报告 | `POST /api/v1/analytics/student-report` | Java 学情模块 |
| 推荐学习计划 | `POST /api/v1/recommendations/learning-plan` | Java 学习模块 |

## AI 学伴请求示例

Java 发给 Python：

```json
{
  "conversation_id": 90001,
  "student_id": 10001,
  "course_id": 1,
  "knowledge_id": 21003,
  "question": "进程和线程到底有什么区别？",
  "recent_messages": [
    {
      "role": "user",
      "content": "什么是进程？"
    },
    {
      "role": "assistant",
      "content": "进程是程序的一次执行过程..."
    }
  ],
  "student_profile": {
    "mastery_score": 62.5,
    "weak_knowledge_names": ["进程调度", "线程同步"]
  }
}
```

Python 返回给 Java：

```json
{
  "answer": "可以把进程理解为资源分配的基本单位，把线程理解为CPU调度的基本单位...",
  "intent": "COMPARE_CONCEPTS",
  "knowledge_id": 21003,
  "confidence": 0.88,
  "resolved_suggestion": true,
  "references": [
    {
      "document_id": "d4cc3e95-5a97-4c6d-a911-83e2fb3b9461",
      "chunk_id": "297163d7-b5fb-4ce3-a8bf-449a7cb88743",
      "title": "操作系统-进程与线程",
      "score": 0.84
    }
  ],
  "escalation_summary": null
}
```

如果 AI 多轮后仍无法解决，Python 返回：

```json
{
  "answer": "这个问题涉及你当前代码或作业上下文，我建议转给老师进一步确认。",
  "intent": "NEEDS_HUMAN_HELP",
  "knowledge_id": 21003,
  "confidence": 0.42,
  "resolved_suggestion": false,
  "references": [],
  "escalation_summary": {
    "title": "进程与线程区别仍未理解",
    "summary": "学生连续追问进程、线程、资源分配、调度单位之间的区别，仍无法区分概念边界。",
    "suggested_target_type": "TEACHER"
  }
}
```

## 掌握度计算边界

第一版掌握度由 Java 规则计算：

```text
掌握度 =
答题正确率 * 50%
+ 学习完成度 * 20%
+ 错题惩罚修正 * 20%
+ AI 交互修正 * 10%
```

Python 负责把这些数据解释成人话：

- 优势知识点。
- 薄弱知识点。
- 学习瓶颈。
- 下一步学习建议。
- 推荐资源和题目。

也就是说，大模型参与“分析和表达”，不直接决定核心业务分数。

## 错误码建议

| code | 含义 |
|---|---|
| `0` | 成功 |
| `40001` | 参数错误 |
| `40100` | 未登录或 Token 失效 |
| `40300` | 无权限 |
| `40400` | 资源不存在 |
| `40900` | 状态冲突，例如考试已提交 |
| `50000` | Java 服务内部错误 |
| `50200` | AI 服务调用失败 |
| `50300` | AI 服务暂不可用 |

