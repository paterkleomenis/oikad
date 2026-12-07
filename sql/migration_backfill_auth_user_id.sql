-- ===========================================================================
-- OIKAD - Migration: keep auth_user_id in sync with student id
-- ===========================================================================
-- Run this in Supabase SQL Editor on existing databases.
--
-- Why: RLS policies compare auth.uid() with dormitory_students.auth_user_id.
-- Students created from the admin panel insert rows with id = auth user id
-- but without auth_user_id, which would block their own document/health
-- uploads. The trigger fills it automatically; the UPDATE repairs old rows.

CREATE OR REPLACE FUNCTION set_student_auth_user_id()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
    IF NEW.auth_user_id IS NULL THEN
        NEW.auth_user_id = NEW.id;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS set_dormitory_students_auth_user_id ON dormitory_students;
CREATE TRIGGER set_dormitory_students_auth_user_id
    BEFORE INSERT OR UPDATE OF id, auth_user_id ON dormitory_students
    FOR EACH ROW EXECUTE FUNCTION set_student_auth_user_id();

UPDATE dormitory_students
SET auth_user_id = id
WHERE auth_user_id IS NULL;
