\set ON_ERROR_STOP on

SELECT rolname, rolsuper, rolcreatedb, rolcreaterole,
       rolcanlogin
FROM pg_roles
WHERE rolname IN ('mixue_admin','mixue_staff');

SELECT r.rolname,
       t.tablename,
       has_table_privilege(
           r.rolname,
           'public.' || t.tablename,
           'SELECT'
       ) AS can_select,
       has_table_privilege(
           r.rolname,
           'public.' || t.tablename,
           'INSERT'
       ) AS can_insert,
       has_table_privilege(
           r.rolname,
           'public.' || t.tablename,
           'UPDATE'
       ) AS can_update,
       has_table_privilege(
           r.rolname,
           'public.' || t.tablename,
           'DELETE'
       ) AS can_delete
FROM pg_roles r
CROSS JOIN pg_tables t
WHERE r.rolname IN ('mixue_admin','mixue_staff')
AND t.schemaname = 'public'
ORDER BY r.rolname, t.tablename;

SELECT r.rolname,
       p.proname,
       has_function_privilege(
           r.rolname,
           p.oid,
           'EXECUTE'
       ) AS can_execute
FROM pg_roles r
CROSS JOIN pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE r.rolname IN ('mixue_admin','mixue_staff')
AND n.nspname = 'public'
AND p.prokind = 'p'
ORDER BY r.rolname, p.proname;
