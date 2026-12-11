-- ===========================================================================
-- OIKAD - Migration: admin access to health forms and health documents
-- ===========================================================================
-- The admin panel signs in as an authenticated user (not service role), so
-- RLS applies. Make sure the admin account can read/update all health data.
--
-- Admin account: admin@admin.com
-- The email fallback makes the policy work immediately for existing sessions;
-- the role metadata makes is_admin() work after the next login/refresh.

UPDATE auth.users
SET raw_user_meta_data =
      jsonb_set(COALESCE(raw_user_meta_data, '{}'::jsonb), '{role}', '"admin"')
WHERE email = 'admin@admin.com';

DROP POLICY IF EXISTS "Admins can manage all health forms" ON student_health_forms;
CREATE POLICY "Admins can manage all health forms"
    ON student_health_forms FOR ALL
    TO authenticated
    USING (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com')
    WITH CHECK (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com');

DROP POLICY IF EXISTS "Admins can view all health documents" ON student_health_documents;
CREATE POLICY "Admins can view all health documents"
    ON student_health_documents FOR SELECT TO authenticated
    USING (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com');

DROP POLICY IF EXISTS "Admins can update health documents" ON student_health_documents;
CREATE POLICY "Admins can update health documents"
    ON student_health_documents FOR UPDATE TO authenticated
    USING (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com');

DROP POLICY IF EXISTS "Admins can delete health documents" ON student_health_documents;
CREATE POLICY "Admins can delete health documents"
    ON student_health_documents FOR DELETE TO authenticated
    USING (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com');

DROP POLICY IF EXISTS "Admins can manage health document files" ON storage.objects;
CREATE POLICY "Admins can manage health document files"
    ON storage.objects FOR ALL TO authenticated
    USING (bucket_id = 'health-documents' AND (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com'))
    WITH CHECK (bucket_id = 'health-documents' AND (is_admin() OR (auth.jwt() ->> 'email') = 'admin@admin.com'));
