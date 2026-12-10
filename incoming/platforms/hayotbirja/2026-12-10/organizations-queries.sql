SELECT column_name,udt_name,is_nullable,is_generated,generation_expression FROM information_schema.columns WHERE table_schema='public' AND table_name='companies' AND column_name IN ('id','inn','title','fulltitle','branches','org_code','parent_org_name','parent_org_inn','is_resident','registration_status','deleted_at','blocked','blocked_from','blocked_to','roles','role','buyer_type_id') ORDER BY ordinal_position;

SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='companies' AND (indexdef ILIKE '%inn%' OR indexdef ILIKE '%branches%' OR indexdef ILIKE '%org_code%') ORDER BY indexname;

SELECT count(*) AS duplicate_inn_groups, max(records) AS max_records_per_inn FROM (SELECT inn,count(*) AS records FROM companies WHERE deleted_at IS NULL AND inn IS NOT NULL GROUP BY inn HAVING count(*)>1) d;

SELECT k.key AS branch_key,jsonb_typeof(k.value) AS value_type,count(*) AS records FROM companies c CROSS JOIN LATERAL jsonb_each(c.branches) k WHERE c.deleted_at IS NULL GROUP BY k.key,jsonb_typeof(k.value) ORDER BY k.key;

SELECT registration_status,count(*) AS records FROM companies WHERE deleted_at IS NULL GROUP BY registration_status ORDER BY registration_status;
