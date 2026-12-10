SELECT table_name,column_name,udt_name,is_nullable FROM information_schema.columns WHERE table_schema='public' AND table_name IN ('ref_enkt_categories','ref_enkt_products','ref_enkt_properties','ref_enkt_values') ORDER BY table_name,ordinal_position;

SELECT p.id::text, p.code::text, p.type, p.name, p.category_id::text, p.deleted_at, p.inserted_at, p.updated_at,
(SELECT row_to_json(c) FROM (SELECT id::text,code::text,name,parent_id::text,deleted_at FROM ref_enkt_categories WHERE id=p.category_id) c) AS category,
(SELECT coalesce(json_agg(pr),'[]'::json) FROM (SELECT q.id::text,q.position_id::text,q.code::text,q.number,q.required,q.name,q.deleted_at,
(SELECT coalesce(json_agg(v),'[]'::json) FROM (SELECT id::text,property_id::text,code::text,number,name,deleted_at FROM ref_enkt_values WHERE property_id=q.id ORDER BY number LIMIT 3) v) AS values
FROM ref_enkt_properties q WHERE q.position_id=p.id ORDER BY q.number LIMIT 2) pr) AS properties
FROM (SELECT s.* FROM (VALUES ('2'),('3')) t(type) CROSS JOIN LATERAL
(SELECT id,code,type,name,category_id,deleted_at,inserted_at,updated_at FROM ref_enkt_products p WHERE p.type=t.type AND p.deleted_at IS NULL AND EXISTS (SELECT 1 FROM ref_enkt_properties x WHERE x.position_id=p.id) LIMIT 1) s) p;

SELECT code::text,type,deleted_at FROM ref_enkt_products WHERE deleted_at IS NOT NULL LIMIT 2;

SELECT id::text,code::text,parent_id::text,name,namea,deleted_at FROM ref_enkt_categories LIMIT 2;
