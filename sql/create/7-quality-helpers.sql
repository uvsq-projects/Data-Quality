CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE FUNCTION quality.parse_numeric(raw_value text)
RETURNS numeric
LANGUAGE sql
IMMUTABLE
STRICT
AS $function$
    SELECT CASE
        WHEN btrim(raw_value) ~ '^[+-]?[0-9]+([.,][0-9]+)?$'
          OR btrim(raw_value)
             ~ '^[+-]?[0-9]{1,3}([[:space:]][0-9]{3})+([.,][0-9]+)?$'
        THEN replace(
            regexp_replace(btrim(raw_value), '[[:space:]]', '', 'g'),
            ',',
            '.'
        )::numeric
    END
$function$;
