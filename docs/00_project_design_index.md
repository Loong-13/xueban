# 智能操作系统学习伙伴平台设计索引

本文档组接续 `chatgpt_technical_selection_advice.md` 的技术选型结论，将项目从“选型建议”推进到“可以开工的设计基线”。

## 项目定位

项目名称建议：

> 基于 Java + Python Agent 的智能操作系统学习伙伴平台

第一版不要做复杂微服务。推荐保持：

```text
Vue 3 + TypeScript
        |
        v
Spring Boot 3 模块化单体
        |
        +-- MySQL: 核心业务数据
        +-- Redis: 缓存、短期会话、排行榜
        +-- MinIO: 视频、PDF、PPT、图片等资源
        |
        v
FastAPI AI 服务
        |
        +-- LangGraph: 学伴 Agent 工作流
        +-- LangChain/RAG: 课程知识库检索
        +-- PostgreSQL + pgvector: 文档 Chunk 与向量
```

核心边界：

- Java 负责系统业务：用户权限、课程章节、知识图谱、资源、学习进度、考试、错题、答疑、学情数据。
- Python 负责 AI 能力：RAG 检索、学伴问答、题目生成、学情报告、个性化建议。
- 前端只调用 Java。Python AI 服务不直接暴露给浏览器。
- 第一版暂不上 MQ、Nacos、Gateway、Neo4j、复杂服务拆分。

## 本次交付文档

| 文件 | 作用 |
|---|---|
| `01_mysql_business_schema.sql` | MySQL 业务库建表 SQL，覆盖用户、课程、知识图谱、资源、学习、考试、答疑、学情、AI 对话记录 |
| `02_pgvector_ai_schema.sql` | PostgreSQL + pgvector AI 知识库表结构，覆盖文档、Chunk、Embedding、Agent 运行记录 |
| `03_backend_module_structure.md` | Spring Boot 模块化单体目录和各模块职责 |
| `04_ai_service_structure.md` | FastAPI + LangGraph AI 服务目录和 Agent 工作流 |
| `05_api_boundaries.md` | 前端到 Java、Java 到 Python 的接口边界与关键接口草案 |

## 推荐开发顺序

1. 用户登录 + RBAC + 基础课程/章节/资源。
2. 知识图谱 + 学习路径 + 学习进度。
3. 题库 + 在线测试 + 答题记录 + 错题本。
4. FastAPI + RAG + LangGraph 学伴问答。
5. AI 题目生成 + AI 学情分析 + 个性化推荐。
6. 教师/同学人工答疑 + WebSocket 完整链路 + Docker Compose 部署。

