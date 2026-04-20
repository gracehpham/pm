-- Project Management System: Core Tables
-- Migration 001

-- ─────────────────────────────────────────
-- CLIENTS
-- ─────────────────────────────────────────
CREATE TABLE clients (
    id               SERIAL PRIMARY KEY,
    name             VARCHAR(255) NOT NULL,
    description      TEXT,
    logo_url         VARCHAR(500),
    contact_name     VARCHAR(255),
    contact_email    VARCHAR(255),
    contact_phone    VARCHAR(50),
    status           VARCHAR(50) NOT NULL DEFAULT 'active'
                         CHECK (status IN ('active', 'inactive', 'prospect')),
    notes            TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────
-- WORKSPACES
-- ─────────────────────────────────────────
CREATE TABLE workspaces (
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(255) NOT NULL,
    description  TEXT,
    client_id    INT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    access_level VARCHAR(50) NOT NULL DEFAULT 'private'
                     CHECK (access_level IN ('public', 'private', 'restricted')),
    -- team_members stored as array of user identifiers (e.g. emails or IDs)
    team_members TEXT[],
    status       VARCHAR(50) NOT NULL DEFAULT 'active'
                     CHECK (status IN ('active', 'archived', 'suspended')),
    notes        TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────
-- PROJECTS
-- ─────────────────────────────────────────
CREATE TABLE projects (
    id                   SERIAL PRIMARY KEY,
    name                 VARCHAR(255) NOT NULL,
    description          TEXT,
    workspace_id         INT NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    owner                VARCHAR(255),
    start_date           DATE,
    due_date             DATE,
    status               VARCHAR(50) NOT NULL DEFAULT 'not_started'
                             CHECK (status IN ('not_started', 'in_progress', 'on_hold', 'completed', 'cancelled')),
    priority             VARCHAR(20) NOT NULL DEFAULT 'medium'
                             CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    completion_percentage NUMERIC(5,2) NOT NULL DEFAULT 0
                             CHECK (completion_percentage BETWEEN 0 AND 100),
    -- dependencies: IDs of projects that must complete before this one
    dependencies         INT[],
    notes                TEXT,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────
-- TASKS
-- ─────────────────────────────────────────
CREATE TABLE tasks (
    id                   SERIAL PRIMARY KEY,
    name                 VARCHAR(255) NOT NULL,
    description          TEXT,
    project_id           INT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    assignee             VARCHAR(255),
    start_date           DATE,
    due_date             DATE,
    status               VARCHAR(50) NOT NULL DEFAULT 'not_started'
                             CHECK (status IN ('not_started', 'in_progress', 'on_hold', 'completed', 'cancelled')),
    priority             VARCHAR(20) NOT NULL DEFAULT 'medium'
                             CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    completion_percentage NUMERIC(5,2) NOT NULL DEFAULT 0
                             CHECK (completion_percentage BETWEEN 0 AND 100),
    dependencies         INT[],
    notes                TEXT,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────
-- SUBTASKS
-- ─────────────────────────────────────────
CREATE TABLE subtasks (
    id                   SERIAL PRIMARY KEY,
    name                 VARCHAR(255) NOT NULL,
    description          TEXT,
    task_id              INT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    assignee             VARCHAR(255),
    start_date           DATE,
    due_date             DATE,
    status               VARCHAR(50) NOT NULL DEFAULT 'not_started'
                             CHECK (status IN ('not_started', 'in_progress', 'on_hold', 'completed', 'cancelled')),
    priority             VARCHAR(20) NOT NULL DEFAULT 'medium'
                             CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    completion_percentage NUMERIC(5,2) NOT NULL DEFAULT 0
                             CHECK (completion_percentage BETWEEN 0 AND 100),
    dependencies         INT[],
    notes                TEXT,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
