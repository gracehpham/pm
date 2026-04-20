-- Project Management System: Templates Table
-- Migration 002

-- Stores reusable project/task/subtask templates.
-- template_type determines the shape of template_data JSON.
--
-- template_data examples:
--   project:  { "tasks": [ { "name": "...", "subtasks": [...] } ] }
--   task:     { "subtasks": [ { "name": "...", "priority": "..." } ] }
--   subtask:  { "name": "...", "priority": "...", "notes": "..." }

CREATE TABLE templates (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    description   TEXT,
    template_type VARCHAR(20) NOT NULL
                      CHECK (template_type IN ('project', 'task', 'subtask')),
    template_data JSONB NOT NULL DEFAULT '{}',
    -- optional: scope a template to a specific workspace or client
    workspace_id  INT REFERENCES workspaces(id) ON DELETE SET NULL,
    client_id     INT REFERENCES clients(id) ON DELETE SET NULL,
    created_by    VARCHAR(255),
    is_global     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
