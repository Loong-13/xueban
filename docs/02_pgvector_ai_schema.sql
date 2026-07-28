-- PostgreSQL + pgvector schema for the AI/RAG service.
-- Adjust vector dimensions according to the embedding model actually used.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS rag_document (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id BIGINT NOT NULL,
  uploader_id BIGINT,
  title VARCHAR(255) NOT NULL,
  source_type VARCHAR(32) NOT NULL, -- PDF/PPT/DOC/TEXT/WEB
  bucket VARCHAR(128),
  object_key VARCHAR(512),
  original_url TEXT,
  mime_type VARCHAR(128),
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING', -- PENDING/PARSED/EMBEDDED/FAILED
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_rag_document_course ON rag_document(course_id);
CREATE INDEX IF NOT EXISTS idx_rag_document_status ON rag_document(status);

CREATE TABLE IF NOT EXISTS rag_document_chunk (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  document_id UUID NOT NULL REFERENCES rag_document(id) ON DELETE CASCADE,
  course_id BIGINT NOT NULL,
  knowledge_id BIGINT,
  chunk_index INT NOT NULL,
  content TEXT NOT NULL,
  token_count INT,
  content_hash VARCHAR(128),
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS uk_rag_chunk_document_index
  ON rag_document_chunk(document_id, chunk_index);
CREATE INDEX IF NOT EXISTS idx_rag_chunk_course ON rag_document_chunk(course_id);
CREATE INDEX IF NOT EXISTS idx_rag_chunk_knowledge ON rag_document_chunk(knowledge_id);
CREATE INDEX IF NOT EXISTS idx_rag_chunk_content_hash ON rag_document_chunk(content_hash);

CREATE TABLE IF NOT EXISTS rag_embedding (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chunk_id UUID NOT NULL UNIQUE REFERENCES rag_document_chunk(id) ON DELETE CASCADE,
  embedding_model VARCHAR(128) NOT NULL,
  embedding vector(1536) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_rag_embedding_vector
  ON rag_embedding
  USING ivfflat (embedding vector_cosine_ops)
  WITH (lists = 100);

CREATE TABLE IF NOT EXISTS agent_run (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id BIGINT,
  student_id BIGINT,
  course_id BIGINT,
  knowledge_id BIGINT,
  run_type VARCHAR(64) NOT NULL, -- CHAT/QUESTION_GENERATION/LEARNING_REPORT/RECOMMENDATION
  input JSONB NOT NULL DEFAULT '{}'::jsonb,
  output JSONB NOT NULL DEFAULT '{}'::jsonb,
  status VARCHAR(32) NOT NULL DEFAULT 'RUNNING', -- RUNNING/SUCCEEDED/FAILED
  error_message TEXT,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  finished_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_agent_run_conversation ON agent_run(conversation_id);
CREATE INDEX IF NOT EXISTS idx_agent_run_student_course ON agent_run(student_id, course_id);
CREATE INDEX IF NOT EXISTS idx_agent_run_type_status ON agent_run(run_type, status);

CREATE TABLE IF NOT EXISTS agent_tool_call (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  run_id UUID NOT NULL REFERENCES agent_run(id) ON DELETE CASCADE,
  tool_name VARCHAR(128) NOT NULL,
  input JSONB NOT NULL DEFAULT '{}'::jsonb,
  output JSONB NOT NULL DEFAULT '{}'::jsonb,
  latency_ms INT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_agent_tool_call_run ON agent_tool_call(run_id);
CREATE INDEX IF NOT EXISTS idx_agent_tool_call_tool ON agent_tool_call(tool_name);

CREATE TABLE IF NOT EXISTS prompt_template (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  template_key VARCHAR(128) NOT NULL UNIQUE,
  title VARCHAR(255) NOT NULL,
  content TEXT NOT NULL,
  version INT NOT NULL DEFAULT 1,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

