


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_graphql" WITH SCHEMA "graphql";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text") RETURNS TABLE("id" "uuid", "name" "text", "phone" "text", "role" "text", "is_active" boolean, "created_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  INSERT INTO public.users (name, phone, password, role)
  VALUES (p_name, p_phone, p_password, 'agent')
  RETURNING 
    users.id,
    users.name,
    users.phone,
    users.role,
    users.is_active,
    users.created_at;
    
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'Phone number % already exists', p_phone;
  WHEN check_violation THEN
    RAISE EXCEPTION 'Invalid role specified';
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error adding agent: %', SQLERRM;
END;
$$;


ALTER FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text", "p_links" "text"[] DEFAULT NULL::"text"[]) RETURNS TABLE("id" "uuid", "name" "text", "phone" "text", "role" "text", "is_active" boolean, "created_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_user_id UUID;
  v_link TEXT;
BEGIN
  -- Insert the user and capture the ID
  INSERT INTO public.users (name, phone, password, role)
  VALUES (p_name, p_phone, p_password, 'agent')
  RETURNING users.id INTO v_user_id;
  
  -- Insert links if provided
  IF p_links IS NOT NULL AND array_length(p_links, 1) > 0 THEN
    FOREACH v_link IN ARRAY p_links
    LOOP
      INSERT INTO public.links (user_id, url)
      VALUES (v_user_id, v_link);
    END LOOP;
  END IF;
  
  -- Return the user data
  RETURN QUERY
  SELECT 
    users.id,
    users.name,
    users.phone,
    users.role,
    users.is_active,
    users.created_at
  FROM public.users
  WHERE users.id = v_user_id;
    
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'Phone number % already exists', p_phone;
  WHEN check_violation THEN
    RAISE EXCEPTION 'Invalid role specified';
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error adding agent: %', SQLERRM;
END;
$$;


ALTER FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text", "p_links" "text"[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."add_package"("p_code" "text", "p_active_time" integer, "p_validity" integer, "p_price" numeric, "p_package_type" "text", "p_name" "text" DEFAULT 'QiS-WiFi'::"text", "p_login_link" "text" DEFAULT 'http://qiswifi.net'::"text") RETURNS TABLE("package_id" "uuid", "success" boolean, "message" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_package_id UUID;
BEGIN
  -- Validate code is not empty
  IF p_code IS NULL OR TRIM(p_code) = '' THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'Package code cannot be empty'::TEXT;
    RETURN;
  END IF;

  -- Validate package_type
  IF p_package_type NOT IN ('7', '15', '30') THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'Invalid package type. Please choose 7, 15, or 30 days'::TEXT;
    RETURN;
  END IF;

  -- Validate numeric values
  IF p_active_time <= 0 THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'Active time must be greater than 0'::TEXT;
    RETURN;
  END IF;

  IF p_validity <= 0 THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'Validity must be greater than 0'::TEXT;
    RETURN;
  END IF;

  IF p_price <= 0 THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'Price must be greater than 0'::TEXT;
    RETURN;
  END IF;

  -- Insert the package
  INSERT INTO public.packages (
    code,
    name,
    active_time,
    validity,
    login_link,
    price,
    package_type,
    status
  )
  VALUES (
    p_code,
    p_name,
    p_active_time,
    p_validity,
    p_login_link,
    p_price,
    p_package_type,
    'available'
  )
  RETURNING id INTO v_package_id;

  RETURN QUERY SELECT 
    v_package_id,
    TRUE,
    v_package_id::TEXT;

EXCEPTION
  WHEN unique_violation THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      'This package code already exists. Please use a different code'::TEXT;
  WHEN OTHERS THEN
    RETURN QUERY SELECT 
      NULL::UUID,
      FALSE,
      ('An error occurred: ' || SQLERRM)::TEXT;
END;
$$;


ALTER FUNCTION "public"."add_package"("p_code" "text", "p_active_time" integer, "p_validity" integer, "p_price" numeric, "p_package_type" "text", "p_name" "text", "p_login_link" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."add_packages_bulk"("p_packages" "jsonb") RETURNS TABLE("package_id" "uuid", "package_code" "text", "success" boolean, "message" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_package JSONB;
  v_package_id UUID;
BEGIN
  -- Loop through each package in the JSON array
  FOR v_package IN SELECT * FROM jsonb_array_elements(p_packages)
  LOOP
    BEGIN
      -- Validate required fields
      IF v_package->>'code' IS NULL OR TRIM(v_package->>'code') = '' THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          COALESCE(v_package->>'code', 'unknown')::TEXT,
          FALSE,
          'Package code cannot be empty'::TEXT;
        CONTINUE;
      END IF;

      IF v_package->>'package_type' NOT IN ('7', '15', '30') THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          'Invalid package type. Please choose 7, 15, or 30 days'::TEXT;
        CONTINUE;
      END IF;

      IF (v_package->>'active_time')::INTEGER <= 0 THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          'Active time must be greater than 0'::TEXT;
        CONTINUE;
      END IF;

      IF (v_package->>'validity')::INTEGER <= 0 THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          'Validity must be greater than 0'::TEXT;
        CONTINUE;
      END IF;

      IF (v_package->>'price')::NUMERIC(10, 2) <= 0 THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          'Price must be greater than 0'::TEXT;
        CONTINUE;
      END IF;

      -- Insert package
      INSERT INTO public.packages (
        code,
        name,
        active_time,
        validity,
        login_link,
        price,
        package_type,
        status
      )
      VALUES (
        v_package->>'code',
        COALESCE(v_package->>'name', 'QiS-WiFi'),
        (v_package->>'active_time')::INTEGER,
        (v_package->>'validity')::INTEGER,
        COALESCE(v_package->>'login_link', 'http://qiswifi.net'),
        (v_package->>'price')::NUMERIC(10, 2),
        v_package->>'package_type',
        'available'
      )
      RETURNING id INTO v_package_id;

      -- Return success with package ID
      RETURN QUERY SELECT 
        v_package_id,
        v_package->>'code',
        TRUE,
        v_package_id::TEXT;

    EXCEPTION
      WHEN unique_violation THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          'This package code already exists. Please use a different code'::TEXT;
      WHEN OTHERS THEN
        RETURN QUERY SELECT 
          NULL::UUID,
          v_package->>'code',
          FALSE,
          ('An error occurred: ' || SQLERRM)::TEXT;
    END;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."add_packages_bulk"("p_packages" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."delete_agent"("p_id" "uuid") RETURNS TABLE("id" "uuid", "message" "text", "links_deleted" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_links_count INTEGER;
BEGIN
  -- Check if user exists and is an agent
  IF NOT EXISTS (
    SELECT 1 FROM public.users 
    WHERE users.id = p_id AND users.role = 'agent'
  ) THEN
    RAISE EXCEPTION 'Agent with id % not found', p_id;
  END IF;

  -- Count links before deletion (optional, for reporting)
  SELECT COUNT(*) INTO v_links_count
  FROM public.links
  WHERE user_id = p_id;

  -- Delete the agent (CASCADE will automatically delete links)
  DELETE FROM public.users
  WHERE users.id = p_id AND users.role = 'agent';

  -- Return success message with count
  RETURN QUERY
  SELECT 
    p_id as id,
    'Agent and associated links deleted successfully'::TEXT as message,
    v_links_count as links_deleted;
    
EXCEPTION
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error deleting agent: %', SQLERRM;
END;
$$;


ALTER FUNCTION "public"."delete_agent"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."delete_package"("p_package_id" "uuid") RETURNS TABLE("success" boolean, "message" "text", "deleted_id" "uuid")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  deleted_count integer;
BEGIN
  DELETE FROM packages
  WHERE id = p_package_id
  RETURNING id INTO deleted_id;
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  
  IF deleted_count > 0 THEN
    success := true;
    message := 'Package deleted successfully';
  ELSE
    success := false;
    message := 'Package not found';
    deleted_id := NULL;
  END IF;
  
  RETURN NEXT;
END;
$$;


ALTER FUNCTION "public"."delete_package"("p_package_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."generate_package"("p_package_type" "text", "p_sold_by" "uuid") RETURNS TABLE("name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_package_id uuid;
  v_name text;
  v_code text;
  v_active_time integer;
  v_validity integer;
  v_login_link text;
  v_price numeric(10, 2);
  v_role text;
BEGIN
  -- Get user role
  SELECT role INTO v_role FROM users WHERE id = p_sold_by;

  -- Select the oldest available package depending on role
  SELECT 
      p.id,
      p.name,
      p.code,
      p.active_time,
      p.validity,
      p.login_link,
      p.price
  INTO 
      v_package_id,
      v_name,
      v_code,
      v_active_time,
      v_validity,
      v_login_link,
      v_price
  FROM packages p
  WHERE 
      p.package_type = p_package_type
      AND p.status = 'available'
      AND (
            v_role = 'admin'
         OR EXISTS (
              SELECT 1 
              FROM links l
              WHERE l.user_id = p_sold_by
                AND l.is_active = TRUE
                AND l.url = p.login_link
         )
      )
  ORDER BY p.created_at ASC
  LIMIT 1
  FOR UPDATE SKIP LOCKED;

  -- If no package found
  IF v_package_id IS NULL THEN
    RAISE EXCEPTION 'No available package found for type: %', p_package_type;
  END IF;

  -- Mark as sold
  UPDATE packages
  SET 
    status = 'sold',
    sold_by = p_sold_by,
    sold_at = NOW()
  WHERE id = v_package_id;

  -- Return selected package values
  RETURN QUERY
  SELECT 
      v_name,
      v_code,
      v_active_time,
      v_validity,
      v_login_link,
      v_price;
END;
$$;


ALTER FUNCTION "public"."generate_package"("p_package_type" "text", "p_sold_by" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_available_packages"("p_limit" integer, "p_offset" integer) RETURNS TABLE("id" "uuid", "name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric, "package_type" "text")
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  select 
    packages.id,
    packages.name,
    packages.code,
    packages.active_time,
    packages.validity,
    packages.login_link,
    packages.price,
    packages.package_type
  from packages
  where status = 'available'
  order by created_at asc  -- oldest first
  limit p_limit
  offset p_offset
$$;


ALTER FUNCTION "public"."get_available_packages"("p_limit" integer, "p_offset" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_lifetime_sale_summary"() RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages 
  WHERE 
    status = 'sold';
$$;


ALTER FUNCTION "public"."get_lifetime_sale_summary"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_month_sale_summary"() RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages 
  WHERE 
    status = 'sold' 
    AND sold_at >= DATE_TRUNC('month', CURRENT_DATE)
    AND sold_at < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month';
$$;


ALTER FUNCTION "public"."get_month_sale_summary"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_monthly_sale_summary_of_an_agent"("p_id" "uuid") RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(p.price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages as p
  WHERE 
    p.status = 'sold' 
    AND p.sold_at >= DATE_TRUNC('month', CURRENT_DATE)
    AND p.sold_at < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month'
    AND p.sold_by = p_id;
$$;


ALTER FUNCTION "public"."get_monthly_sale_summary_of_an_agent"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_monthly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) RETURNS TABLE("id" "uuid", "name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric, "package_type" "text", "sold_at" timestamp with time zone)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    packages.id,
    packages.name,
    packages.code,
    packages.active_time,
    packages.validity,
    packages.login_link,
    packages.price,
    packages.package_type,
    packages.sold_at
  FROM packages
  WHERE 
    packages.status = 'sold'
    AND packages.sold_by = p_id
    AND packages.sold_at >= DATE_TRUNC('month', CURRENT_DATE)
    AND packages.sold_at < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month'
  ORDER BY packages.sold_at DESC
  LIMIT p_limit
  OFFSET p_offset
$$;


ALTER FUNCTION "public"."get_monthly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_number_of_packages"("p_status" "text") RETURNS TABLE("total_count" bigint)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT COUNT(*)::BIGINT 
  FROM packages
  WHERE status = p_status;
$$;


ALTER FUNCTION "public"."get_number_of_packages"("p_status" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_package_stats"() RETURNS TABLE("package_type" "text", "price" numeric, "count" bigint)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT package_type, price, COUNT(*) 
  FROM packages 
  WHERE status = 'available'
  GROUP BY package_type, price
  ORDER BY package_type::int ASC;
$$;


ALTER FUNCTION "public"."get_package_stats"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_package_stats"("p_user_id" "uuid") RETURNS TABLE("package_type" "text", "price" numeric, "count" bigint)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  WITH user_role AS (
    SELECT role 
    FROM users 
    WHERE id = p_user_id
  )
  SELECT 
      p.package_type,
      p.price,
      COUNT(*) AS count
  FROM packages p
  WHERE 
      p.status = 'available'
      AND (
            (SELECT role FROM user_role) = 'admin'
         OR EXISTS (
              SELECT 1 
              FROM links l
              WHERE l.user_id = p_user_id
                AND l.is_active = TRUE
                AND l.url = p.login_link
         )
      )
  GROUP BY p.package_type, p.price
  ORDER BY p.package_type::int ASC;
$$;


ALTER FUNCTION "public"."get_package_stats"("p_user_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_sold_packages"("p_limit" integer, "p_offset" integer) RETURNS TABLE("id" "uuid", "name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric, "package_type" "text", "sold_by" "uuid", "sold_by_name" "text", "sold_at" timestamp without time zone)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  select 
    packages.id,
    packages.name,
    packages.code,
    packages.active_time,
    packages.validity,
    packages.login_link,
    packages.price,
    packages.package_type,
    packages.sold_by,
    users.name as sold_by_name,
    packages.sold_at
  from packages
  left join users on packages.sold_by = users.id
  where packages.status = 'sold'
  order by packages.sold_at desc
  limit p_limit
  offset p_offset
$$;


ALTER FUNCTION "public"."get_sold_packages"("p_limit" integer, "p_offset" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_today_sale_summary"() RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages 
  WHERE 
    status = 'sold' 
    AND sold_at >= CURRENT_DATE 
    AND sold_at < CURRENT_DATE + INTERVAL '1 day';
$$;


ALTER FUNCTION "public"."get_today_sale_summary"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_today_sale_summary_of_agents"() RETURNS TABLE("rank" bigint, "id" "uuid", "name" "text", "total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$SELECT 
  RANK() OVER (ORDER BY COALESCE(SUM(p.price), 0) DESC)::BIGINT AS rank,
  u.id AS id,
  u.name AS name,
  COALESCE(COUNT(p.id), 0)::BIGINT AS total_count,
  COALESCE(SUM(p.price), 0)::NUMERIC(10, 2) AS total_price
FROM users AS u
LEFT JOIN packages AS p ON u.id = p.sold_by
  AND p.status = 'sold' 
  AND p.sold_at >= CURRENT_DATE 
  AND p.sold_at < CURRENT_DATE + INTERVAL '1 day'
WHERE u.role = 'agent'
GROUP BY u.id, u.name
ORDER BY total_price DESC;$$;


ALTER FUNCTION "public"."get_today_sale_summary_of_agents"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_today_sale_summary_of_an_agent"("p_id" "uuid") RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(p.price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages as p
  WHERE 
    p.status = 'sold' 
    AND p.sold_at::date = CURRENT_DATE
    AND p.sold_by = p_id;
$$;


ALTER FUNCTION "public"."get_today_sale_summary_of_an_agent"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_today_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) RETURNS TABLE("id" "uuid", "name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric, "package_type" "text", "sold_at" timestamp with time zone)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    packages.id,
    packages.name,
    packages.code,
    packages.active_time,
    packages.validity,
    packages.login_link,
    packages.price,
    packages.package_type,
    packages.sold_at
  FROM packages
  WHERE 
    packages.status = 'sold'
    AND packages.sold_by = p_id
    AND packages.sold_at::date = CURRENT_DATE
  ORDER BY packages.sold_at DESC
  LIMIT p_limit
  OFFSET p_offset
$$;


ALTER FUNCTION "public"."get_today_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_urls"("p_user_id" "uuid" DEFAULT NULL::"uuid") RETURNS TABLE("url" "text", "total_count" integer)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT 
    l.url AS url,
    COUNT(*)::INTEGER AS total_count
  FROM public.links l
  WHERE l.is_active = true
    AND (p_user_id IS NULL OR l.user_id = p_user_id)
  GROUP BY l.url
  ORDER BY total_count DESC, l.url;
END;
$$;


ALTER FUNCTION "public"."get_urls"("p_user_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_user_info"("p_id" "uuid") RETURNS TABLE("name" "text", "phone" "text", "password" "text", "role" "text", "links" "text"[])
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT 
    u.name,
    u.phone,
    u.password,
    u.role,
    COALESCE(
      ARRAY_AGG(l.url ORDER BY l.created_at) FILTER (WHERE l.url IS NOT NULL),
      ARRAY[]::TEXT[]
    ) AS links
  FROM public.users u
  LEFT JOIN public.links l ON u.id = l.user_id AND l.is_active = true
  WHERE u.id = p_id
  GROUP BY u.id, u.name, u.phone, u.password, u.role;
END;
$$;


ALTER FUNCTION "public"."get_user_info"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_week_sale_summary"() RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages 
  WHERE 
    status = 'sold' 
    AND sold_at >= DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days'
    AND sold_at < DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days' + INTERVAL '1 week';
$$;


ALTER FUNCTION "public"."get_week_sale_summary"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_weekly_sale_summary_of_an_agent"("p_id" "uuid") RETURNS TABLE("total_count" bigint, "total_price" numeric)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    COUNT(*)::BIGINT AS total_count,
    COALESCE(SUM(p.price), 0)::NUMERIC(10, 2) AS total_price
  FROM packages as p
  WHERE 
    p.status = 'sold' 
    AND p.sold_at >= DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days'
    AND p.sold_at < DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days' + INTERVAL '1 week'
    AND p.sold_by = p_id;
$$;


ALTER FUNCTION "public"."get_weekly_sale_summary_of_an_agent"("p_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_weekly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) RETURNS TABLE("id" "uuid", "name" "text", "code" "text", "active_time" integer, "validity" integer, "login_link" "text", "price" numeric, "package_type" "text", "sold_at" timestamp with time zone)
    LANGUAGE "sql" SECURITY DEFINER
    AS $$
  SELECT 
    packages.id,
    packages.name,
    packages.code,
    packages.active_time,
    packages.validity,
    packages.login_link,
    packages.price,
    packages.package_type,
    packages.sold_at
  FROM packages
  WHERE 
    packages.status = 'sold'
    AND packages.sold_by = p_id
    AND packages.sold_at >= DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days'
    AND packages.sold_at < DATE_TRUNC('week', CURRENT_DATE + INTERVAL '2 days') - INTERVAL '2 days' + INTERVAL '1 week'
  ORDER BY packages.sold_at DESC
  LIMIT p_limit
  OFFSET p_offset
$$;


ALTER FUNCTION "public"."get_weekly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."login"("p_input" "jsonb") RETURNS TABLE("id" "uuid", "name" "text", "role" "text", "message" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_phone text;
  v_password text;
begin
  v_phone := p_input->>'p_phone';
  v_password := p_input->>'p_password';

  -- Return user info if login succeeds
  return query
  select u.id, u.name, u.role, 'success'::text
  from users u
  where u.phone = v_phone
    and u.password = v_password;

  -- Return failed if no user found
  if not found then
    return query
    select null::uuid, null::text, null::text, 'failed'::text;
  end if;
end;
$$;


ALTER FUNCTION "public"."login"("p_input" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."restore_package"("p_package_id" "uuid") RETURNS TABLE("success" boolean, "message" "text", "package_id" "uuid")
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  updated_count integer;
BEGIN
  UPDATE packages
  SET 
    status = 'available',
    sold_by = NULL,
    sold_at = NULL
  WHERE id = p_package_id;
  
  GET DIAGNOSTICS updated_count = ROW_COUNT;
  
  IF updated_count > 0 THEN
    success := true;
    message := 'Package restored successfully';
    package_id := p_package_id;
  ELSE
    success := false;
    message := 'Package not found';
    package_id := NULL;
  END IF;
  
  RETURN NEXT;
END;
$$;


ALTER FUNCTION "public"."restore_package"("p_package_id" "uuid") OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."packages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" DEFAULT 'QiS-WiFi'::"text" NOT NULL,
    "code" "text" NOT NULL,
    "active_time" integer NOT NULL,
    "validity" integer NOT NULL,
    "login_link" "text" DEFAULT 'http://qiswifi.net'::"text" NOT NULL,
    "price" numeric(10,2) NOT NULL,
    "package_type" "text" NOT NULL,
    "status" "text" DEFAULT 'available'::"text" NOT NULL,
    "sold_by" "uuid",
    "sold_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "packages_package_type_check" CHECK (("package_type" = ANY (ARRAY['7'::"text", '15'::"text", '30'::"text"]))),
    CONSTRAINT "packages_status_check" CHECK (("status" = ANY (ARRAY['available'::"text", 'sold'::"text"])))
);


ALTER TABLE "public"."packages" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_package"("p_id" "uuid", "p_name" "text" DEFAULT NULL::"text", "p_code" "text" DEFAULT NULL::"text", "p_active_time" integer DEFAULT NULL::integer, "p_validity" integer DEFAULT NULL::integer, "p_login_link" "text" DEFAULT NULL::"text", "p_price" numeric DEFAULT NULL::numeric, "p_package_type" "text" DEFAULT NULL::"text", "p_status" "text" DEFAULT NULL::"text", "p_sold_by" "uuid" DEFAULT NULL::"uuid", "p_sold_at" timestamp with time zone DEFAULT NULL::timestamp with time zone) RETURNS TABLE("success" boolean, "message" "text", "updated_package" "public"."packages")
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
  v_exists BOOLEAN;
  v_code_exists BOOLEAN;
  v_package packages;  -- Add this variable
BEGIN
  -- Check if package exists
  SELECT EXISTS(SELECT 1 FROM packages WHERE id = p_id) INTO v_exists;
  
  IF NOT v_exists THEN
    RETURN QUERY SELECT FALSE, 'Package not found'::TEXT, NULL::packages;
    RETURN;
  END IF;
  
  -- Check if new code already exists (if code is being updated)
  IF p_code IS NOT NULL THEN
    SELECT EXISTS(
      SELECT 1 FROM packages 
      WHERE code = p_code AND id != p_id
    ) INTO v_code_exists;
    
    IF v_code_exists THEN
      RETURN QUERY SELECT FALSE, 'Package code already exists'::TEXT, NULL::packages;
      RETURN;
    END IF;
  END IF;
  
  -- Validate package_type if provided
  IF p_package_type IS NOT NULL AND p_package_type NOT IN ('7', '15', '30') THEN
    RETURN QUERY SELECT FALSE, 'Invalid package_type. Must be 7, 15, or 30'::TEXT, NULL::packages;
    RETURN;
  END IF;
  
  -- Validate status if provided
  IF p_status IS NOT NULL AND p_status NOT IN ('available', 'sold') THEN
    RETURN QUERY SELECT FALSE, 'Invalid status. Must be available or sold'::TEXT, NULL::packages;
    RETURN;
  END IF;
  
  -- Update the package (only non-null parameters) and get the result
  UPDATE packages
  SET
    name = COALESCE(p_name, name),
    code = COALESCE(p_code, code),
    active_time = COALESCE(p_active_time, active_time),
    validity = COALESCE(p_validity, validity),
    login_link = COALESCE(p_login_link, login_link),
    price = COALESCE(p_price, price),
    package_type = COALESCE(p_package_type, package_type),
    status = COALESCE(p_status, status),
    sold_by = COALESCE(p_sold_by, sold_by),
    sold_at = COALESCE(p_sold_at, sold_at),
    updated_at = NOW()
  WHERE id = p_id
  RETURNING * INTO v_package;  -- Store the updated package
  
  -- Return the success result
  RETURN QUERY SELECT TRUE, 'Package updated successfully'::TEXT, v_package;
  
EXCEPTION
  WHEN OTHERS THEN
    RETURN QUERY SELECT FALSE, SQLERRM::TEXT, NULL::packages;
END;
$$;


ALTER FUNCTION "public"."update_package"("p_id" "uuid", "p_name" "text", "p_code" "text", "p_active_time" integer, "p_validity" integer, "p_login_link" "text", "p_price" numeric, "p_package_type" "text", "p_status" "text", "p_sold_by" "uuid", "p_sold_at" timestamp with time zone) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text" DEFAULT NULL::"text", "p_phone" "text" DEFAULT NULL::"text", "p_password" "text" DEFAULT NULL::"text", "p_is_active" boolean DEFAULT NULL::boolean) RETURNS TABLE("id" "uuid", "name" "text", "phone" "text", "role" "text", "is_active" boolean, "updated_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
  -- Check if user exists and is an agent
  IF NOT EXISTS (
    SELECT 1 FROM public.users 
    WHERE users.id = p_id
  ) THEN
    RAISE EXCEPTION 'Agent with id % not found', p_id;
  END IF;

  -- Update only the fields that are provided (not NULL)
  RETURN QUERY
  UPDATE public.users
  SET 
    name = COALESCE(p_name, users.name),
    phone = COALESCE(p_phone, users.phone),
    password = COALESCE(p_password, users.password),
    is_active = COALESCE(p_is_active, users.is_active),
    updated_at = NOW()
  WHERE users.id = p_id
  RETURNING 
    users.id,
    users.name,
    users.phone,
    users.role,
    users.is_active,
    users.updated_at;
    
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'Phone number % already exists', p_phone;
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error updating agent: %', SQLERRM;
END;
$$;


ALTER FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text" DEFAULT NULL::"text", "p_phone" "text" DEFAULT NULL::"text", "p_password" "text" DEFAULT NULL::"text", "p_is_active" boolean DEFAULT NULL::boolean, "p_links" "text"[] DEFAULT NULL::"text"[]) RETURNS TABLE("id" "uuid", "name" "text", "phone" "text", "role" "text", "is_active" boolean, "updated_at" timestamp with time zone)
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
  v_link TEXT;
BEGIN
  -- Check if user exists
  IF NOT EXISTS (
    SELECT 1 FROM public.users 
    WHERE users.id = p_id
  ) THEN
    RAISE EXCEPTION 'User with id % not found', p_id;
  END IF;

  -- Update user details only for provided fields
  UPDATE public.users
  SET 
    name = COALESCE(p_name, users.name),
    phone = COALESCE(p_phone, users.phone),
    password = COALESCE(p_password, users.password),
    is_active = COALESCE(p_is_active, users.is_active),
    updated_at = NOW()
  WHERE users.id = p_id;

  -- Update links if provided (replace all existing links)
  IF p_links IS NOT NULL THEN
    -- Delete existing links
    DELETE FROM public.links WHERE user_id = p_id;
    
    -- Insert new links if array is not empty
    IF array_length(p_links, 1) > 0 THEN
      FOREACH v_link IN ARRAY p_links
      LOOP
        INSERT INTO public.links (user_id, url)
        VALUES (p_id, v_link);
      END LOOP;
    END IF;
  END IF;

  -- Return updated user data
  RETURN QUERY
  SELECT 
    users.id,
    users.name,
    users.phone,
    users.role,
    users.is_active,
    users.updated_at
  FROM public.users
  WHERE users.id = p_id;
    
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'Phone number % already exists', p_phone;
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error updating user: %', SQLERRM;
END;
$$;


ALTER FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean, "p_links" "text"[]) OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."links" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "url" "text" NOT NULL,
    "is_active" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."links" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."users" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "phone" "text" NOT NULL,
    "password" "text" NOT NULL,
    "role" "text" DEFAULT 'agent'::"text" NOT NULL,
    "is_active" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "users_role_check" CHECK (("role" = ANY (ARRAY['admin'::"text", 'agent'::"text"])))
);


ALTER TABLE "public"."users" OWNER TO "postgres";


ALTER TABLE ONLY "public"."links"
    ADD CONSTRAINT "links_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."packages"
    ADD CONSTRAINT "packages_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."packages"
    ADD CONSTRAINT "packages_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_phone_key" UNIQUE ("phone");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_pkey" PRIMARY KEY ("id");



CREATE INDEX "idx_links_is_active" ON "public"."links" USING "btree" ("is_active");



CREATE INDEX "idx_links_user_id" ON "public"."links" USING "btree" ("user_id");



CREATE INDEX "idx_packages_sold_at" ON "public"."packages" USING "btree" ("sold_at");



CREATE INDEX "idx_packages_status" ON "public"."packages" USING "btree" ("status");



CREATE INDEX "idx_packages_type_status" ON "public"."packages" USING "btree" ("package_type", "status");



CREATE INDEX "idx_packages_type_status_created" ON "public"."packages" USING "btree" ("package_type", "status", "created_at");



CREATE INDEX "idx_users_role" ON "public"."users" USING "btree" ("role");



ALTER TABLE ONLY "public"."links"
    ADD CONSTRAINT "links_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."packages"
    ADD CONSTRAINT "packages_sold_by_fkey" FOREIGN KEY ("sold_by") REFERENCES "public"."users"("id") ON DELETE SET NULL;



ALTER TABLE "public"."links" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."packages" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."users" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";

























































































































































GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text", "p_links" "text"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text", "p_links" "text"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."add_agent"("p_name" "text", "p_phone" "text", "p_password" "text", "p_links" "text"[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."add_package"("p_code" "text", "p_active_time" integer, "p_validity" integer, "p_price" numeric, "p_package_type" "text", "p_name" "text", "p_login_link" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."add_package"("p_code" "text", "p_active_time" integer, "p_validity" integer, "p_price" numeric, "p_package_type" "text", "p_name" "text", "p_login_link" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."add_package"("p_code" "text", "p_active_time" integer, "p_validity" integer, "p_price" numeric, "p_package_type" "text", "p_name" "text", "p_login_link" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."add_packages_bulk"("p_packages" "jsonb") TO "anon";
GRANT ALL ON FUNCTION "public"."add_packages_bulk"("p_packages" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."add_packages_bulk"("p_packages" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "public"."delete_agent"("p_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."delete_agent"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."delete_agent"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."delete_package"("p_package_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."delete_package"("p_package_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."delete_package"("p_package_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."generate_package"("p_package_type" "text", "p_sold_by" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."generate_package"("p_package_type" "text", "p_sold_by" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."generate_package"("p_package_type" "text", "p_sold_by" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_available_packages"("p_limit" integer, "p_offset" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."get_available_packages"("p_limit" integer, "p_offset" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_available_packages"("p_limit" integer, "p_offset" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."get_lifetime_sale_summary"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_lifetime_sale_summary"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_lifetime_sale_summary"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_month_sale_summary"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_month_sale_summary"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_month_sale_summary"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_monthly_sale_summary_of_an_agent"("p_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_monthly_sale_summary_of_an_agent"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_monthly_sale_summary_of_an_agent"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_monthly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."get_monthly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_monthly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."get_number_of_packages"("p_status" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_number_of_packages"("p_status" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_number_of_packages"("p_status" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_package_stats"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_package_stats"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_package_stats"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_package_stats"("p_user_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_package_stats"("p_user_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_package_stats"("p_user_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_sold_packages"("p_limit" integer, "p_offset" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."get_sold_packages"("p_limit" integer, "p_offset" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_sold_packages"("p_limit" integer, "p_offset" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."get_today_sale_summary"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_agents"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_agents"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_agents"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_an_agent"("p_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_an_agent"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_today_sale_summary_of_an_agent"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_today_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."get_today_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_today_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."get_urls"("p_user_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_urls"("p_user_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_urls"("p_user_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_user_info"("p_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_user_info"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_user_info"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_week_sale_summary"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_week_sale_summary"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_week_sale_summary"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_weekly_sale_summary_of_an_agent"("p_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_weekly_sale_summary_of_an_agent"("p_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_weekly_sale_summary_of_an_agent"("p_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_weekly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."get_weekly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_weekly_sold_packages_of_agent"("p_id" "uuid", "p_limit" integer, "p_offset" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."login"("p_input" "jsonb") TO "anon";
GRANT ALL ON FUNCTION "public"."login"("p_input" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."login"("p_input" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "public"."restore_package"("p_package_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."restore_package"("p_package_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."restore_package"("p_package_id" "uuid") TO "service_role";



GRANT ALL ON TABLE "public"."packages" TO "anon";
GRANT ALL ON TABLE "public"."packages" TO "authenticated";
GRANT ALL ON TABLE "public"."packages" TO "service_role";



GRANT ALL ON FUNCTION "public"."update_package"("p_id" "uuid", "p_name" "text", "p_code" "text", "p_active_time" integer, "p_validity" integer, "p_login_link" "text", "p_price" numeric, "p_package_type" "text", "p_status" "text", "p_sold_by" "uuid", "p_sold_at" timestamp with time zone) TO "anon";
GRANT ALL ON FUNCTION "public"."update_package"("p_id" "uuid", "p_name" "text", "p_code" "text", "p_active_time" integer, "p_validity" integer, "p_login_link" "text", "p_price" numeric, "p_package_type" "text", "p_status" "text", "p_sold_by" "uuid", "p_sold_at" timestamp with time zone) TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_package"("p_id" "uuid", "p_name" "text", "p_code" "text", "p_active_time" integer, "p_validity" integer, "p_login_link" "text", "p_price" numeric, "p_package_type" "text", "p_status" "text", "p_sold_by" "uuid", "p_sold_at" timestamp with time zone) TO "service_role";



GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean, "p_links" "text"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean, "p_links" "text"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_user_details"("p_id" "uuid", "p_name" "text", "p_phone" "text", "p_password" "text", "p_is_active" boolean, "p_links" "text"[]) TO "service_role";


















GRANT ALL ON TABLE "public"."links" TO "anon";
GRANT ALL ON TABLE "public"."links" TO "authenticated";
GRANT ALL ON TABLE "public"."links" TO "service_role";



GRANT ALL ON TABLE "public"."users" TO "anon";
GRANT ALL ON TABLE "public"."users" TO "authenticated";
GRANT ALL ON TABLE "public"."users" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";































