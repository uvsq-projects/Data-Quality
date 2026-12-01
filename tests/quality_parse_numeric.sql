DO $test$
BEGIN
    IF quality.parse_numeric('16 800') <> 16800 THEN
        RAISE EXCEPTION 'Embedded-space integer was not parsed';
    END IF;

    IF quality.parse_numeric('1 234 567,50') <> 1234567.50 THEN
        RAISE EXCEPTION 'Grouped decimal with comma was not parsed';
    END IF;

    IF quality.parse_numeric('-12.5') <> -12.5 THEN
        RAISE EXCEPTION 'Signed decimal was not parsed';
    END IF;

    IF quality.parse_numeric('12 34') IS NOT NULL THEN
        RAISE EXCEPTION 'Malformed digit grouping was accepted';
    END IF;

    IF quality.parse_numeric('salary') IS NOT NULL THEN
        RAISE EXCEPTION 'Text was accepted as a numeric value';
    END IF;

    IF quality.parse_numeric('   ') IS NOT NULL THEN
        RAISE EXCEPTION 'Whitespace-only input was accepted';
    END IF;
END
$test$;
