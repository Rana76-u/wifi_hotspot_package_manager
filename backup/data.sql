SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict za9XZphD7drYijqxXKfVNZp3kbJ60iJ22a0sJxxpbFSbw8l8zHbqVC5d40JVctz

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."audit_log_entries" ("instance_id", "id", "payload", "created_at", "ip_address") FROM stdin;
\.


--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."custom_oauth_providers" ("id", "provider_type", "identifier", "name", "client_id", "client_secret", "acceptable_client_ids", "scopes", "pkce_enabled", "attribute_mapping", "authorization_params", "enabled", "email_optional", "issuer", "discovery_url", "skip_nonce_check", "cached_discovery", "discovery_cached_at", "authorization_url", "token_url", "userinfo_url", "jwks_uri", "created_at", "updated_at", "custom_claims_allowlist", "client_auth_method", "client_assertion_audience") FROM stdin;
\.


--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."flow_state" ("id", "user_id", "auth_code", "code_challenge_method", "code_challenge", "provider_type", "provider_access_token", "provider_refresh_token", "created_at", "updated_at", "authentication_method", "auth_code_issued_at", "invite_token", "referrer", "oauth_client_state_id", "linking_target_id", "email_optional") FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."users" ("instance_id", "id", "aud", "role", "email", "encrypted_password", "email_confirmed_at", "invited_at", "confirmation_token", "confirmation_sent_at", "recovery_token", "recovery_sent_at", "email_change_token_new", "email_change", "email_change_sent_at", "last_sign_in_at", "raw_app_meta_data", "raw_user_meta_data", "is_super_admin", "created_at", "updated_at", "phone", "phone_confirmed_at", "phone_change", "phone_change_token", "phone_change_sent_at", "email_change_token_current", "email_change_confirm_status", "banned_until", "reauthentication_token", "reauthentication_sent_at", "is_sso_user", "deleted_at", "is_anonymous") FROM stdin;
\.


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") FROM stdin;
\.


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."instances" ("id", "uuid", "raw_base_config", "created_at", "updated_at") FROM stdin;
\.


--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."oauth_clients" ("id", "client_secret_hash", "registration_type", "redirect_uris", "grant_types", "client_name", "client_uri", "logo_uri", "created_at", "updated_at", "deleted_at", "client_type", "token_endpoint_auth_method") FROM stdin;
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."sessions" ("id", "user_id", "created_at", "updated_at", "factor_id", "aal", "not_after", "refreshed_at", "user_agent", "ip", "tag", "oauth_client_id", "refresh_token_hmac_key", "refresh_token_counter", "scopes") FROM stdin;
\.


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") FROM stdin;
\.


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."mfa_factors" ("id", "user_id", "friendly_name", "factor_type", "status", "created_at", "updated_at", "secret", "phone", "last_challenged_at", "web_authn_credential", "web_authn_aaguid", "last_webauthn_challenge_data") FROM stdin;
\.


--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."mfa_challenges" ("id", "factor_id", "created_at", "verified_at", "ip_address", "otp_code", "web_authn_session_data") FROM stdin;
\.


--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."mfa_recovery_code_sets" ("id", "user_id", "mfa_factor_id", "failed_verification_count", "verification_locked_until", "created_at", "updated_at") FROM stdin;
\.


--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."mfa_recovery_codes" ("id", "mfa_recovery_code_set_id", "code_hash", "consumed_at", "created_at") FROM stdin;
\.


--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."oauth_authorizations" ("id", "authorization_id", "client_id", "user_id", "redirect_uri", "scope", "state", "resource", "code_challenge", "code_challenge_method", "response_type", "status", "authorization_code", "created_at", "expires_at", "approved_at", "nonce") FROM stdin;
\.


--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."oauth_client_states" ("id", "provider_type", "code_verifier", "created_at") FROM stdin;
\.


--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."oauth_consents" ("id", "user_id", "client_id", "scopes", "granted_at", "revoked_at") FROM stdin;
\.


--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."one_time_tokens" ("id", "user_id", "token_type", "token_hash", "relates_to", "created_at", "updated_at", "expires_at", "link_token_hash") FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."refresh_tokens" ("instance_id", "id", "token", "user_id", "revoked", "created_at", "updated_at", "parent", "session_id") FROM stdin;
\.


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."sso_providers" ("id", "resource_id", "created_at", "updated_at", "disabled") FROM stdin;
\.


--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."saml_providers" ("id", "sso_provider_id", "entity_id", "metadata_xml", "metadata_url", "attribute_mapping", "created_at", "updated_at", "name_id_format", "dedicated_scope") FROM stdin;
\.


--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."saml_relay_states" ("id", "sso_provider_id", "request_id", "for_email", "redirect_to", "created_at", "updated_at", "flow_state_id") FROM stdin;
\.


--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."scim_tokens" ("id", "sso_provider_id", "token_hash", "prefix", "created_at", "expires_at", "revoked_at", "last_used_at") FROM stdin;
\.


--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."scim_users" ("id", "sso_provider_id", "user_id", "resource", "created_at", "updated_at", "deleted_at") FROM stdin;
\.


--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."sso_domains" ("id", "sso_provider_id", "domain", "created_at", "updated_at") FROM stdin;
\.


--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."webauthn_challenges" ("id", "user_id", "challenge_type", "session_data", "created_at", "expires_at") FROM stdin;
\.


--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

COPY "auth"."webauthn_credentials" ("id", "user_id", "credential_id", "public_key", "attestation_type", "aaguid", "sign_count", "transports", "backup_eligible", "backed_up", "friendly_name", "created_at", "updated_at", "last_used_at") FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY "public"."users" ("id", "name", "phone", "password", "role", "is_active", "created_at", "updated_at") FROM stdin;
bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	Md Shahin Miya	10	20	admin	t	2025-10-19 16:28:49.781157+00	2025-11-20 20:01:59.164796+00
ad90e831-fbea-4973-bdf0-7cf457c35365	suhel.net	0559028780	Suhel1397	agent	t	2025-10-19 16:28:49.781157+00	2026-01-06 18:34:40.703885+00
93166368-de98-4d88-aaa7-086334d78a02	sahadat	0533010183	Sahadat	agent	t	2025-11-25 14:53:25.919544+00	2026-01-06 19:53:46.150105+00
34859951-a60b-4d6c-96cd-f8563f468f99	saeid rafaya noton camp	179373	saeid179	agent	t	2025-12-04 22:08:51.39703+00	2026-01-06 19:54:51.86447+00
338691b8-d57c-4f2b-8c2c-999a6a1636e9	tarek.net	0503165393	tarek1	agent	t	2025-11-28 15:15:20.207956+00	2026-01-06 19:56:32.721068+00
\.


--
-- Data for Name: links; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY "public"."links" ("id", "user_id", "url", "is_active", "created_at", "updated_at") FROM stdin;
a05703e3-64bb-4d27-bb9e-6f2f5df9c889	ad90e831-fbea-4973-bdf0-7cf457c35365	http://suhel.net	t	2026-01-06 18:34:40.703885+00	2026-01-06 18:34:40.703885+00
f50572ef-e045-4258-aeee-5708dd548c8e	93166368-de98-4d88-aaa7-086334d78a02	http://qiswifi.net	t	2026-01-06 19:53:46.150105+00	2026-01-06 19:53:46.150105+00
3c7ef427-eb06-49a4-9670-c82f15507f78	93166368-de98-4d88-aaa7-086334d78a02	http://777.net	t	2026-01-06 19:53:46.150105+00	2026-01-06 19:53:46.150105+00
57adfd28-0cb1-4e0c-b176-b2f4468a5e9d	338691b8-d57c-4f2b-8c2c-999a6a1636e9	https://tarek.net	t	2026-01-06 19:56:32.721068+00	2026-01-06 19:56:32.721068+00
\.


--
-- Data for Name: packages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY "public"."packages" ("id", "name", "code", "active_time", "validity", "login_link", "price", "package_type", "status", "sold_by", "sold_at", "created_at", "updated_at") FROM stdin;
bdabfc28-2694-4851-bfe7-81a2337b7466		8352304	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-10 19:14:12.412198+00	2025-12-10 20:29:34.696675+00	2025-12-10 20:29:34.696675+00
cf14ec7b-dbba-48b0-b565-095801c10797	777	182512	30	30	http://777.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:07:16.339891+00	2025-12-10 20:06:25.612096+00	2025-12-10 20:06:25.612096+00
2a8a19da-82c4-4a2b-8264-34d150416cf3		7136226	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 03:05:07.464671+00	2025-12-10 20:31:26.144569+00	2025-12-10 20:31:26.144569+00
4600e502-9cd1-4b9a-bc75-ecdc17b6085b		6464737	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 14:26:57.95084+00	2025-12-10 20:31:51.025644+00	2025-12-10 20:31:51.025644+00
e64045dd-9417-4941-b5c9-c4e5b021a0f6	777.net	892160	30	30	http://777.net	40.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-11 14:51:29.626055+00	2026-01-06 19:44:09.614571+00	2026-01-06 19:44:09.614571+00
c9f2ce6d-8964-47b6-a3b2-0de537397173	777.net	366335	30	30	http://777.net	40.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-11 14:52:14.416041+00	2026-01-06 19:44:40.713352+00	2026-01-06 19:44:40.713352+00
ca80959f-96a2-4685-a767-8cbacbc217ff		2509985	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 14:52:52.889182+00	2025-12-10 20:32:19.850734+00	2025-12-10 20:32:19.850734+00
904e1aaa-8411-4825-ba0d-d7815c6ac744	QiS-WiFi	824549	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-05 21:08:10.314833+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
ef01de6b-19b0-44c3-a762-3044c2b6638f	QiS-WiFi	506113	7	6	http://qiswifi.net	15.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 07:54:45.648551+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
695c3a83-c710-42d5-99c8-eea996a5aa65	QiS-WiFi	506112	7	6	http://qiswifi.net	15.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 08:07:16.540967+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
60ada624-d960-4dd5-93fb-c9f3a2229c83	QiS-WiFi	824547	30	29	http://qiswifi.net	100.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:03:30.685715+00	2025-10-19 15:22:58.185167+00	2025-10-26 17:45:15.379531+00
f1af4967-140f-4611-af1c-009d4e495a0e	tarek	000014	30	30	http://tarek.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:03:40.747771+00	2025-10-31 12:53:40.580197+00	2025-11-23 11:05:51.956491+00
ac585e98-8211-442d-8b93-3dcf312e498b	Tarek.net	30	30	254367	http://tarek.net	246436.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:06.190605+00	2025-11-18 14:03:47.869416+00	2025-11-18 14:03:47.869416+00
4b509ecc-394a-4d63-b468-df6830fcb15e	777	192168652	30	30	http://777.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:30.534098+00	2025-12-10 20:03:13.062612+00	2025-12-10 20:03:13.062612+00
8b27e882-8005-4dd3-8119-e2f262beb799		9020556	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 15:08:43.559321+00	2025-12-10 20:32:42.94998+00	2025-12-10 20:32:42.94998+00
f6b28879-01fb-43cf-ac76-841921369b15		8312831	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 18:30:08.258562+00	2025-12-10 20:33:14.264632+00	2025-12-10 20:33:14.264632+00
ffd4b42f-3aa9-4c4f-bb98-a1e63615b171		5167021	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 18:33:40.176586+00	2025-12-10 20:34:14.1561+00	2025-12-10 20:34:14.1561+00
2b642fcf-684a-476a-8888-32a7beb89dfd		6552281	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-12 03:12:21.471809+00	2025-12-10 20:34:34.653735+00	2025-12-10 20:34:34.653735+00
9d761a01-5576-476c-ad52-ea067ddf3cca	777.net	7093310	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-16 15:30:20.962054+00	2026-01-06 20:01:04.498503+00	2026-01-06 20:01:04.498503+00
15c09228-a4da-4ffb-a8b6-95f745872c26	777.net	5458359	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 04:25:50.829365+00	2026-01-06 20:01:31.354544+00	2026-01-06 20:01:31.354544+00
e0bde124-b35b-408f-bcdb-f398f0272102	qiswifi.net	210057	7	30	http://qiswifi.net	50.00	7	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 17:41:32.770588+00	2026-01-06 19:28:10.728386+00	2026-01-06 19:28:10.728386+00
57da5857-2d22-4da2-933f-c99ffc4dd631	777.net	6219991	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 17:42:39.595469+00	2026-01-06 20:04:48.907437+00	2026-01-06 20:04:48.907437+00
c79de71c-b5ed-477a-95be-b3586a0dedcd		1249019	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:31:59.198903+00	2025-12-10 20:16:43.071458+00	2025-12-10 20:16:43.071458+00
198e02d7-a699-4344-8630-7d5011d69ca0	777.net	8031448	15	15	http://777.net	20.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2026-01-18 07:04:40.893173+00	2026-01-06 20:05:10.817462+00	2026-01-06 20:05:10.817462+00
549b031b-06da-4450-a42b-b9a0542eafa4		4171784	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-12 18:01:02.820497+00	2025-12-10 20:16:15.179625+00	2025-12-10 20:16:15.179625+00
5224c338-9f81-4c06-a274-c7155cef99c9		1382450	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-18 15:44:33.090084+00	2025-12-10 20:26:40.000752+00	2025-12-10 20:26:40.000752+00
dce99411-9428-4044-8116-480e51eb8d77		7902029	30	30	http://tarek.net	50.00	30	available	\N	\N	2025-12-10 20:33:50.004205+00	2025-12-10 20:33:50.004205+00
a9c8fb76-e124-44fe-a05e-6d7eba36a915	777.net	740734	30	30	http://777.net	40.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-21 15:43:20.769297+00	2026-01-06 19:45:28.900826+00	2026-01-06 19:45:28.900826+00
9339d1b7-daf4-4d84-a5db-218ec09f94bf	qiswifi.net	439696	7	30	http://qiswifi.net	50.00	7	available	\N	\N	2026-01-06 19:29:29.134217+00	2026-01-06 19:29:29.134217+00
53a8bc36-8136-4efa-9adc-c44e2c2efa91	qiswifi.net	079926	7	30	http://qiswifi.net	50.00	7	available	\N	\N	2026-01-06 19:29:58.024434+00	2026-01-06 19:29:58.024434+00
a21a1e4d-aefa-4669-9382-2775e51af86d	qiswifi.net	078221	7	30	http://qiswifi.net	50.00	7	available	\N	\N	2026-01-06 19:30:29.707451+00	2026-01-06 19:30:29.707451+00
3a207c06-722a-4d58-8659-63ee79a96487	777.net	025924	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:46:38.535632+00	2026-01-06 19:46:38.535632+00
44f312ff-d3ed-4c46-87de-1d80f01b4054	777.net	145395	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:47:07.408755+00	2026-01-06 19:47:07.408755+00
11898cd4-83d3-4754-9ac3-0d35b4f97543	777.net	613473	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:47:34.970313+00	2026-01-06 19:47:34.970313+00
b09533ec-69dc-4a47-a201-3599c44ed04e	777.net	616443	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:48:00.215628+00	2026-01-06 19:48:00.215628+00
5c1fa2af-06d2-47dd-8b44-b519950ee7d6	777.net	358481	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:48:23.412203+00	2026-01-06 19:48:23.412203+00
b478e8d8-73ce-412d-ab59-fd9648218d4a	777.net	948951	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-23 16:11:54.642901+00	2026-01-06 20:33:06.173254+00	2026-01-06 20:33:06.173254+00
2c69799c-960b-4ee7-a095-f3cf55a33b17	777.net	572833	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:49:05.114802+00	2026-01-06 19:49:05.114802+00
b760f933-34f1-44e6-9e44-3647b7478ae5	777.net	912560	30	30	http://777.net	40.00	30	available	\N	\N	2026-01-06 19:49:23.194857+00	2026-01-06 19:49:23.194857+00
3945bd0f-5337-484d-8d8b-e87fd0d67002	777.net	792537	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:04:04.279858+00	2026-01-06 21:04:04.279858+00
909dfcc8-1e9e-4523-8ac0-1936c2c7292f	777.net	130842	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:06:14.643804+00	2026-01-06 21:06:14.643804+00
dc3a7c1f-48c9-438f-b5a0-ba2dbf696990	777.net	639891	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:12:18.641849+00	2026-01-06 21:12:18.641849+00
fb6d8219-7396-4075-9436-1d2441592e3a	777.net	672019	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:14:49.002032+00	2026-01-06 21:14:49.002032+00
86e29f2b-f259-474a-87cd-de1e591627bc	777.net	661110	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:16:01.849775+00	2026-01-06 21:16:01.849775+00
a1ad9a70-2a6e-4d51-b68a-d349bdb5b4dc	777.net	897788	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:17:33.556028+00	2026-01-06 21:17:33.556028+00
0adb2f1a-c2cc-49ff-a467-088238c421b8	777.net	088283	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:18:55.554+00	2026-01-06 21:18:55.554+00
9152b6c5-5caf-42fc-ac97-3b63e511cb05	777.net	250863	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:19:20.587731+00	2026-01-06 21:19:20.587731+00
c199c209-e014-4fa9-b969-c9b936a1b248	777.net	520928	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:20:40.04732+00	2026-01-06 21:20:40.04732+00
e0e3bb05-8866-49ca-963b-5e36faa75947	777.net	784281	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:21:06.79287+00	2026-01-06 21:21:06.79287+00
455d15ce-331c-46cc-b4af-6df073852d0b	777.net	860868	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-23 16:13:25.071879+00	2026-01-06 20:33:31.11734+00	2026-01-06 20:33:31.11734+00
7e2c7c03-a26c-4495-a694-93cdf7e4f990	qiswifi.net	830128	7	30	http://qiswifi.net	50.00	7	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-23 17:13:16.202069+00	2026-01-06 19:29:00.498295+00	2026-01-06 19:29:00.498295+00
ee786865-0177-47e1-88db-8bc27e2e6be7	777.net	171277	30	30	http://777.net	40.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-23 17:33:00.857988+00	2026-01-06 19:45:54.649841+00	2026-01-06 19:45:54.649841+00
f25a255c-3bb1-4b38-8e59-58c50014ac46	777.net	626897	30	30	http://777.net	40.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-23 18:37:10.988633+00	2026-01-06 19:46:15.331174+00	2026-01-06 19:46:15.331174+00
45bb6a5e-f0e3-4e72-960a-ac63e76a69ed	777.net	3872095	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-09 12:43:32.261611+00	2026-01-06 19:51:03.318117+00	2026-01-06 19:51:03.318117+00
05ceb754-c94e-4216-8bb0-919f5811a1c0		4685755	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-10 16:05:47.849585+00	2025-12-10 20:28:37.575313+00	2025-12-10 20:28:37.575313+00
e30f2c5b-63e3-42a4-af69-99f058dc2c7c		2593588	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-10 18:37:54.581207+00	2025-12-10 20:29:09.952017+00	2025-12-10 20:29:09.952017+00
e6ed96b0-5435-408b-9cd7-9f162c86d38f	suhel.net	970554	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-14 10:09:31.842242+00	2026-01-06 19:17:46.552818+00	2026-01-06 19:17:46.552818+00
8e69f92a-abec-4d3d-86ad-dbf80825083d	777.net	3724680	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 04:28:41.524607+00	2026-01-06 20:02:18.054732+00	2026-01-06 20:02:18.054732+00
f24005bb-dc64-4276-af5a-6423c5b0a633	777.net	8430942	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-19 18:48:51.664625+00	2026-01-06 20:05:55.486889+00	2026-01-06 20:05:55.486889+00
2be448c4-1573-42e8-9cce-c9f88b7e3972	777.net	8086290	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-20 18:13:29.044605+00	2026-01-06 20:06:22.303962+00	2026-01-06 20:06:22.303962+00
677286a3-d995-4dce-ad09-6b5b0e816d23	777.net	437880	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-24 05:11:39.733739+00	2026-01-06 20:34:06.490805+00	2026-01-06 20:34:06.490805+00
e3441083-aaaf-4d19-8e97-117456db4483	QiS-WiFi	506111	7	6	http://qiswifi.net	15.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 08:09:51.462003+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
a9c51fbd-3ddf-45f3-968b-8e096fa8b337	QiS-WiFi	000004	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 08:12:55.738289+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
63126de3-1685-45b5-9739-975e52d9c46c	QiS-WiFi	000001	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 08:16:58.115824+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
4cd54f15-ebd6-4ae6-baa4-7db9b289a860	QiS-WiFi	000005	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-06 08:28:04.656536+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
59f037d1-6c80-4ed7-9256-366638649ae0	QiS-WiFi	000002	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-08 09:00:06.556797+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
dacafd3c-48d7-4741-917b-d6bb286b5b6c	QiS-WiFi	000003	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-08 09:01:54.082437+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
d5df91c1-cb75-4cd8-8231-b7d4d4ab16bf	QiS-WiFi	000016	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-08 09:05:38.672411+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
0c6451ab-09b4-4d47-b0ea-afeebcd99980	QiS-WiFi	000019	7	6	http://qiswifi.net	25.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 19:58:47.618047+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
17845931-5e57-4f7b-b891-ab7cf177523d		3693372	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:34:42.281612+00	2025-12-10 20:17:32.39095+00	2025-12-10 20:17:32.39095+00
afed4657-95f5-436f-94ad-182ef50984a9	QiS-WiFi	713221	15	14	http://qiswifi.net	25.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:39.555473+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
a06dedcf-30c7-4af4-b4aa-87efd060b926		9787358	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:36:20.812083+00	2025-12-10 20:19:12.503594+00	2025-12-10 20:19:12.503594+00
d1b42ae2-699b-44f5-b41b-e6a6fdc32d20	suhel.net	3543361	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-12 11:22:08.164896+00	2025-12-10 20:12:59.50388+00	2025-12-10 20:18:03.172951+00
d4d6df2a-3f2c-4e24-8b59-9276ef6c80c6	QiS-WiFi	713222	15	14	http://qiswifi.net	25.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:41.33023+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
322522ea-88f5-4957-9c36-f146cb63e1e6	QiS-WiFi	000008	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:43.334879+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
74183aac-d416-4a2d-a4ca-20520949a6b2		5761293	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-29 17:23:56.14524+00	2025-12-10 20:27:25.394393+00	2025-12-10 20:27:25.394393+00
5aa8b820-5478-47cb-bd7f-9d134fe5eacc	suhel.net	900853	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:19:01.378761+00	2026-01-06 19:19:01.378761+00
857c9c15-678d-4a03-97d1-20a7269b1cad	qiswifi.net	461741	7	30	http://qiswifi.net	50.00	7	available	\N	\N	2026-01-06 19:31:09.688802+00	2026-01-06 19:31:09.688802+00
d7d5a893-2831-4929-bbb2-192ea75d9610	qiswifi.net	967039	7	30	http://qiswifi.net	50.00	7	available	\N	\N	2026-01-06 19:31:41.949197+00	2026-01-06 19:31:41.949197+00
3a1a37ba-6823-42b2-b898-4ef7c4e23be6	QiS-WiFi	000012	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:16.298101+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
0dab0c8d-4360-439b-b26d-13c9321ac567	QiS-WiFi	000013	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:25.783607+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
ffd3367e-6143-42fb-8a43-4c2b73dbe4e1	QiS-WiFi	713223	15	14	http://qiswifi.net	25.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:31.022643+00	2025-10-19 15:22:58.185167+00	2025-10-19 15:22:58.185167+00
0adf2dc7-113b-462a-8c0d-5d61f892b186	Tarek.net	24538	7	245378	http://tarek.net	5453.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:32.925917+00	2025-11-18 14:05:44.666431+00	2025-11-18 14:05:44.666431+00
702a08e2-2aeb-4801-9d4a-2eae3bb0f775	terek.net	253514	7	7	http://tarek.net	35.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:35.051207+00	2025-11-19 21:12:50.117573+00	2025-11-19 21:12:50.117573+00
05db5e12-5df1-486f-9415-6c513bfd8abc	Tarek.net	179245	7	7	tarek.net	10.00	7	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:37.474796+00	2025-12-04 22:10:16.878175+00	2025-12-04 22:10:16.878175+00
004ab228-b3ae-49d7-b3fb-5a5635a3ad97	QiS-WiFi	000007	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:45.498378+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
9b786c3b-065e-4afa-877c-ebdb11f68ef2	QiS-WiFi	000015	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:47.46436+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
97ed0e61-c545-4b77-accb-c536d79ad582	QiS-WiFi	000009	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:49.345499+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
59614d23-1db1-4888-8828-3872cada8287	QiS-WiFi	000018	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:56.08545+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
8e97383a-f252-46a1-b783-003dc10d2d11	QiS-WiFi	000020	30	29	http://qiswifi.net	35.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:59.899391+00	2025-10-31 12:53:40.580197+00	2025-11-04 18:40:41.358855+00
0481dd10-ab2c-49fb-928f-073d30f657de	QiS-WiFi	000011	30	29	http://qiswifi.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:01.882939+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
efe37d59-b686-400c-965c-9e6bd8e579f9	tareknet	077041	30	31	http://tarek.net	25.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:03.798142+00	2025-11-08 08:41:51.411738+00	2025-11-08 08:41:51.411738+00
e765c1a5-e5c2-45ec-b83c-7e59f1e2b718	Tarek.net	251325	30	30	http://tarek.net	1000.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:08.043935+00	2025-11-21 21:07:15.159948+00	2025-11-21 21:07:15.159948+00
bdf1db4a-ca2e-4ff8-bfe2-0290af5be448	Tarek.net	251235	30	31	http://tarek.net	20.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:10.038987+00	2025-11-21 21:15:53.503977+00	2025-11-21 21:15:53.503977+00
5ddb7a24-4d0a-44cc-aa80-7027f0137e09	tarek.net	2513256	30	30	http://tarek.net	50.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:11.906518+00	2025-11-23 15:44:20.02876+00	2025-11-23 15:44:20.02876+00
72db3e15-ea7b-4ba9-a8fd-e4dacfae91b9	tarek.net	989975	30	30	http://tarek.net	50.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:15.051255+00	2025-11-28 16:37:50.48392+00	2025-11-28 16:43:09.648591+00
251d6773-99a2-4001-9efd-ea67d824cd82	qiswifi.net	883355	30	29	http://qiswifi.net	50.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:20.405803+00	2025-11-28 16:49:50.548449+00	2025-11-28 16:50:56.770147+00
58a0ba1c-aee3-42c4-ae67-a0237b4ad053	Tarek.net	173521	30	7	http://tarek.net	5.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:22.244769+00	2025-11-28 16:59:14.969766+00	2025-11-28 16:59:14.969766+00
34ae003b-ddab-4e66-bbf2-ee42ee067887	Tarek.net	96458	30	30	http://tarek.net	8.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:24.526565+00	2025-11-28 17:00:08.503794+00	2025-11-28 17:00:08.503794+00
b14ee97f-1a76-40f4-a623-4d9efe46b319	suhel.net	312251	30	30	http://suhel.net	50.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:26.475042+00	2025-11-28 17:07:02.127123+00	2025-11-28 17:07:02.127123+00
a9cf40f4-f025-4af9-bac4-fb92932a6440	suhel.net	9861234	30	30	http://suhel.net	40.00	30	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:05:28.328976+00	2025-11-28 18:43:56.837467+00	2025-11-28 18:43:56.837467+00
e1b949e1-ed59-4dc1-9588-aad4a6b472ed	777.net	726684	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 20:34:32.743006+00	2026-01-06 20:34:32.743006+00
c08eb803-cbc2-4144-8150-97c249e725f7	777.net	974597	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 20:35:02.416722+00	2026-01-06 20:35:02.416722+00
1e3deb5f-e72b-4aca-942d-7ff9ca812799	777.net	051956	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 20:35:22.88156+00	2026-01-06 20:35:22.88156+00
bc61a7e8-55fa-45c4-a21d-f92e6efbfef2	777.net	037297	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:05:01.603369+00	2026-01-06 21:05:01.603369+00
1b2a6afd-d9e4-425a-852d-54c3bae7f140	777.net	273360	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:07:16.619161+00	2026-01-06 21:07:16.619161+00
fe692975-94e7-461a-ae02-7cca43d94dcf	777.net	295095	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:12:51.197565+00	2026-01-06 21:12:51.197565+00
3a936ed8-1dce-48a9-829a-71ae760e37d7	777.net	149506	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:13:10.066924+00	2026-01-06 21:13:10.066924+00
d8514eed-3de7-452c-9667-b537fab07530	QiS-WiFi	000010	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:51.233025+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
39f38489-638d-4012-8281-ce5e2786e16e	QiS-WiFi	000017	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:53.311809+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
f048cbc4-c783-4c1f-9465-c4a1ff117985	QiS-WiFi	000006	15	14	http://qiswifi.net	35.00	15	sold	bf7920e8-c8fc-4a2e-be43-a1349a9eca6b	2025-12-10 20:04:57.980668+00	2025-10-31 12:53:40.580197+00	2025-10-31 12:53:40.580197+00
db9b96df-e301-4660-aac9-c6f4d7b50d29	777.net	0453086	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-10 05:00:54.120397+00	2026-01-06 19:59:16.885488+00	2026-01-06 19:59:16.885488+00
a30823ca-362e-4676-8fe8-645c3355e170		9784256	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-11 03:04:06.429738+00	2025-12-10 20:30:10.759373+00	2025-12-10 20:30:10.759373+00
c95de3ef-5d7b-407e-9dee-ec74ad0158d0	qiswifi.net	145170	30	30	http://qiswifi.net	50.00	30	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-11 14:49:50.357402+00	2026-01-06 19:32:37.212039+00	2026-01-06 19:32:37.212039+00
bb1b297d-2b03-48d5-ae21-dc6e2d1de801	777.net	5839770	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-14 18:12:27.372449+00	2026-01-06 19:59:49.853154+00	2026-01-06 19:59:49.853154+00
70846091-ba66-4d99-8e28-114e11acd715	777.net	2059063	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 04:30:56.245628+00	2026-01-06 20:03:19.896423+00	2026-01-06 20:03:19.896423+00
cd55bbf1-7c2f-4365-8aa6-7400715ce80c	777.net	5694033	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-17 16:25:44.941467+00	2026-01-06 20:03:52.235332+00	2026-01-06 20:03:52.235332+00
5a5d5828-a0ea-4224-a0b3-23098175aa56	suhel.net	214884	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:18:20.771694+00	2026-01-06 19:18:20.771694+00
8a46053a-2fce-4602-92c5-f3ff24a7e3fa	777.net	191405	15	15	http://777.net	20.00	15	sold	93166368-de98-4d88-aaa7-086334d78a02	2026-01-21 19:40:16.018393+00	2026-01-06 20:32:31.677456+00	2026-01-06 20:32:31.677456+00
50f0184d-5f49-4b70-9c86-a985fa5103a9		6498960	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:37:43.982181+00	2025-12-10 20:20:35.109942+00	2025-12-10 20:20:35.109942+00
a98048a8-f501-484a-b68a-3eff49509cba		5333528	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:38:55.50506+00	2025-12-10 20:22:02.832286+00	2025-12-10 20:22:02.832286+00
ee7710ba-5422-4d69-be8a-ef8a9e153497		6944546	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:40:01.079458+00	2025-12-10 20:22:43.006853+00	2025-12-10 20:22:43.006853+00
eb8de6e1-ba52-4ccd-9a0a-915a39de0bb4		5402587	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:51:21.332482+00	2025-12-10 20:23:14.193452+00	2025-12-10 20:23:14.193452+00
9e923214-6a07-4402-bbb8-a1b37393a8bb		7042452	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:54:51.971606+00	2025-12-10 20:24:06.667154+00	2025-12-10 20:24:06.667154+00
7a6e0a3a-d2e0-426f-a52f-8d2e1d47e3ee		9828496	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-11 18:56:00.478942+00	2025-12-10 20:24:32.970241+00	2025-12-10 20:24:32.970241+00
de65432f-05be-4757-83e0-d196edb554e1		4813928	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-12 16:56:48.493285+00	2025-12-10 20:15:01.603416+00	2025-12-10 20:17:50.377573+00
3da5a893-5b23-44f4-9675-d777e252c04d		2281922	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-13 13:57:55.742891+00	2025-12-10 20:24:55.955556+00	2025-12-10 20:24:55.955556+00
3b55e608-bf73-49c0-b81f-e2a20b0544a3		8216908	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2025-12-13 17:14:41.334028+00	2025-12-10 20:25:22.213269+00	2025-12-10 20:25:22.213269+00
a39f20f6-f727-4c9e-9671-7a9b0f871bab	suhel.net	082658	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:19:50.735259+00	2026-01-06 19:19:50.735259+00
b5fcd569-e5f9-45bd-989a-a1f6f3bc88ad	suhel.net	419490	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:20:19.337436+00	2026-01-06 19:20:19.337436+00
9dd591a6-2a88-4768-ac87-90e4d7aea537	suhel.net	199775	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:20:43.84363+00	2026-01-06 19:20:43.84363+00
d15ce575-2804-49af-8fc6-20189bbaa048	suhel.net	176121	30	30	http://suhel.net	50.00	30	available	\N	\N	2026-01-06 19:21:10.708773+00	2026-01-06 19:21:10.708773+00
2dc05c67-4e1a-4eb0-ba57-42de52d57d70	777.net	545507	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 20:36:04.090434+00	2026-01-06 21:02:31.739202+00
9edae235-1c9c-43ce-9bdf-d5dc54e0c9a4	777.net	022113	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:05:34.117853+00	2026-01-06 21:05:34.117853+00
9561f377-6b31-415d-888f-b6b7d44b3aba	777.net	613767	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:08:11.623332+00	2026-01-06 21:08:11.623332+00
2d2683a9-59ad-45c4-818a-2faa1c9511ce	777.net	317807	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:13:46.986809+00	2026-01-06 21:13:46.986809+00
325c9670-fe97-4973-a862-12e5fe659fee	777.net	060063	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:15:28.900107+00	2026-01-06 21:15:28.900107+00
001c0617-d555-4734-9991-c311e61d373d	777.net	062023	15	18	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:16:33.557121+00	2026-01-06 21:16:33.557121+00
8b3c5ddd-b7ca-40f6-902e-8f663373f241	777.net	949893	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:17:00.169182+00	2026-01-06 21:17:00.169182+00
38998b81-acf3-45e5-84b3-7fa4340e602d	777.net	214845	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:18:12.88148+00	2026-01-06 21:18:12.88148+00
1398ee71-713c-4222-8b91-42838ae03687	777.net	562719	15	15	http://777.net	20.00	15	available	\N	\N	2026-01-06 21:19:53.701562+00	2026-01-06 21:19:53.701562+00
6378a6c5-0fce-4936-9c0a-bbad8278d235		1917184	30	30	http://suhel.net	50.00	30	sold	ad90e831-fbea-4973-bdf0-7cf457c35365	2026-01-08 15:02:38.348553+00	2025-12-10 20:28:14.089016+00	2025-12-10 20:28:14.089016+00
\.


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."buckets" ("id", "name", "owner", "created_at", "updated_at", "public", "avif_autodetection", "file_size_limit", "allowed_mime_types", "owner_id", "type", "versioning_status", "lifecycle_configuration", "lifecycle_configuration_generation") FROM stdin;
\.


--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."bucket_lifecycle_states" ("bucket_id", "generation", "next_run_at", "claim_id", "claim_until", "continuation", "last_started_at", "last_completed_at", "last_success_at", "last_result", "failure_count", "last_error", "updated_at") FROM stdin;
\.


--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."buckets_analytics" ("name", "type", "format", "created_at", "updated_at", "id", "deleted_at") FROM stdin;
\.


--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."buckets_vectors" ("id", "type", "created_at", "updated_at") FROM stdin;
\.


--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."lifecycle_abandoned_artifacts" ("bucket_id", "key", "name", "version", "attempted_at") FROM stdin;
\.


--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."objects" ("id", "bucket_id", "name", "owner", "created_at", "updated_at", "last_accessed_at", "metadata", "version", "owner_id", "user_metadata", "archived_at", "is_delete_marker", "is_versioned") FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."s3_multipart_uploads" ("id", "in_progress_size", "upload_signature", "bucket_id", "key", "version", "owner_id", "created_at", "user_metadata", "metadata") FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."s3_multipart_uploads_parts" ("id", "upload_id", "size", "part_number", "bucket_id", "key", "etag", "owner_id", "version", "created_at") FROM stdin;
\.


--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

COPY "storage"."vector_indexes" ("id", "name", "bucket_id", "data_type", "dimension", "distance_metric", "metadata_configuration", "created_at", "updated_at") FROM stdin;
\.


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: supabase_auth_admin
--

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 1, false);


--
-- PostgreSQL database dump complete
--

-- \unrestrict za9XZphD7drYijqxXKfVNZp3kbJ60iJ22a0sJxxpbFSbw8l8zHbqVC5d40JVctz

RESET ALL;
