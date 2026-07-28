# FastAPI AI 服务设计

AI 服务独立为 Python FastAPI 项目，负责 RAG、Agent、多轮问答、题目生成、学情分析。它不直接面对浏览器，由 Java 后端统一鉴权和转发。

## 推荐目录

```text
ai-service/
├── pyproject.toml
├── .env.example
├── app/
│   ├── main.py
│   ├── api/
│   │   └── v1/
│   │       ├── router.py
│   │       ├── chat.py
│   │       ├── rag.py
│   │       ├── question.py
│   │       ├── analytics.py
│   │       └── recommendation.py
│   ├── core/
│   │   ├── config.py
│   │   ├── logging.py
│   │   └── security.py
│   ├── schemas/
│   │   ├── chat.py
│   │   ├── rag.py
│   │   ├── question.py
│   │   └── analytics.py
│   ├── graphs/
│   │   ├── tutor_graph.py
│   │   ├── question_generation_graph.py
│   │   └── learning_report_graph.py
│   ├── services/
│   │   ├── llm_service.py
│   │   ├── embedding_service.py
│   │   ├── rag_service.py
│   │   ├── document_parser.py
│   │   ├── question_generator.py
│   │   ├── learning_report_service.py
│   │   └── recommendation_service.py
│   ├── repositories/
│   │   ├── vector_repository.py
│   │   ├── document_repository.py
│   │   └── agent_run_repository.py
│   ├── tools/
│   │   ├── retriever_tool.py
│   │   ├── knowledge_locator_tool.py
│   │   └── answer_quality_tool.py
│   └── workers/
│       └── document_tasks.py
└── tests/
```

## 学伴 Agent 工作流

使用 LangGraph 编排，不要把所有逻辑塞进一个大函数。

```text
用户问题
  |
  v
意图识别 classify_intent
  |
  v
问题改写 rewrite_question
  |
  v
知识点定位 locate_knowledge
  |
  v
RAG 检索 retrieve_context
  |
  v
生成回答 generate_answer
  |
  v
判断是否解决 evaluate_resolution
  |
  +-- 置信度高/可回答 -> 返回答案
  |
  +-- 置信度低/多轮未解决 -> 生成转人工摘要
```

建议返回结构化结果：

```json
{
  "answer": "进程是程序的一次执行过程...",
  "intent": "CONCEPT_EXPLANATION",
  "knowledge_id": 10021,
  "confidence": 0.86,
  "resolved_suggestion": true,
  "references": [
    {
      "document_id": "uuid",
      "chunk_id": "uuid",
      "title": "操作系统第2章 进程管理",
      "score": 0.82
    }
  ],
  "escalation_summary": null
}
```

## RAG 文档处理流程

```text
Java 上传资源到 MinIO
  |
  v
Java 调用 Python /rag/documents/ingest
  |
  v
Python 拉取文件或读取 URL
  |
  v
文档解析 PDF/PPT/DOC
  |
  v
Chunk 切分
  |
  v
Embedding
  |
  v
写入 PostgreSQL + pgvector
```

第一版可以用 FastAPI BackgroundTasks。等文档量和并发上来，再考虑 Celery + Redis。

## AI 能力边界

| 能力 | 输入 | 输出 | 保存位置 |
|---|---|---|---|
| AI 学伴问答 | 学生问题、课程、知识点、最近消息 | 回答、知识点、引用、置信度 | Java 保存会话和消息，Python 保存运行轨迹 |
| RAG 入库 | 文档位置、课程、知识点 | 文档处理状态 | PostgreSQL + pgvector |
| 自动出题 | 课程、知识点、难度、题型、数量 | 题目草稿 JSON | Java 审核后写 MySQL |
| 学情分析 | 学习记录、答题记录、掌握度 | 总结、薄弱点、建议 | Java 写 `student_learning_report` |
| 个性化推荐 | 掌握度、错题、学习路径 | 推荐知识点/资源/题目 | Java 可缓存或保存 |

