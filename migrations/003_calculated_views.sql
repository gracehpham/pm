-- Project Management System: Calculated Views
-- Migration 003
--
-- These views expose derived/calculated fields without storing redundant data.

-- ─────────────────────────────────────────
-- TASK PROGRESS VIEW
-- Subtask count, completed subtasks, task progress, days until due, overdue flag
-- ─────────────────────────────────────────
CREATE OR REPLACE VIEW task_progress AS
SELECT
    t.id                                                        AS task_id,
    t.name                                                      AS task_name,
    t.project_id,
    t.assignee,
    t.due_date,
    t.status,
    t.priority,
    t.completion_percentage,
    COUNT(s.id)                                                 AS subtask_count,
    COUNT(s.id) FILTER (WHERE s.status = 'completed')          AS completed_subtasks,
    CASE
        WHEN COUNT(s.id) = 0 THEN t.completion_percentage
        ELSE ROUND(
            COUNT(s.id) FILTER (WHERE s.status = 'completed')::NUMERIC
            / COUNT(s.id) * 100, 2
        )
    END                                                         AS task_progress,
    (t.due_date - CURRENT_DATE)                                AS days_until_due,
    (t.due_date < CURRENT_DATE AND t.status <> 'completed')    AS is_overdue
FROM tasks t
LEFT JOIN subtasks s ON s.task_id = t.id
GROUP BY t.id;

-- ─────────────────────────────────────────
-- PROJECT PROGRESS VIEW
-- Task count, completed tasks, overall progress, days until due, overdue flag
-- ─────────────────────────────────────────
CREATE OR REPLACE VIEW project_progress AS
SELECT
    p.id                                                        AS project_id,
    p.name                                                      AS project_name,
    p.workspace_id,
    p.owner,
    p.due_date,
    p.status,
    p.priority,
    p.completion_percentage,
    COUNT(t.id)                                                 AS task_count,
    COUNT(t.id) FILTER (WHERE t.status = 'completed')          AS completed_tasks,
    CASE
        WHEN COUNT(t.id) = 0 THEN p.completion_percentage
        ELSE ROUND(
            COUNT(t.id) FILTER (WHERE t.status = 'completed')::NUMERIC
            / COUNT(t.id) * 100, 2
        )
    END                                                         AS overall_progress,
    (p.due_date - CURRENT_DATE)                                AS days_until_due,
    (p.due_date < CURRENT_DATE AND p.status <> 'completed')    AS is_overdue
FROM projects p
LEFT JOIN tasks t ON t.project_id = p.id
GROUP BY p.id;

-- ─────────────────────────────────────────
-- AUTO-UPDATE updated_at via trigger function
-- ─────────────────────────────────────────
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_clients_updated_at    BEFORE UPDATE ON clients    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_workspaces_updated_at BEFORE UPDATE ON workspaces FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_projects_updated_at   BEFORE UPDATE ON projects   FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_tasks_updated_at      BEFORE UPDATE ON tasks      FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_subtasks_updated_at   BEFORE UPDATE ON subtasks   FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_templates_updated_at  BEFORE UPDATE ON templates  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ─────────────────────────────────────────
-- INDEXES for common query patterns
-- ─────────────────────────────────────────
CREATE INDEX idx_workspaces_client_id  ON workspaces(client_id);
CREATE INDEX idx_projects_workspace_id ON projects(workspace_id);
CREATE INDEX idx_projects_status       ON projects(status);
CREATE INDEX idx_tasks_project_id      ON tasks(project_id);
CREATE INDEX idx_tasks_status          ON tasks(status);
CREATE INDEX idx_tasks_assignee        ON tasks(assignee);
CREATE INDEX idx_subtasks_task_id      ON subtasks(task_id);
CREATE INDEX idx_subtasks_status       ON subtasks(status);
CREATE INDEX idx_templates_type        ON templates(template_type);
