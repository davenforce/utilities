-- OMS PostgreSQL schemas (oms_core)
-- Source: information_schema.columns WHERE table_schema = 'public'
-- Queried: 2026-04-01

-- party
-- party_type: 'PERSON' (contractors), 'ORGANIZATION' (clients)
-- status: 'ACTIVE', 'INACTIVE'
-- external_id: Settlement IC_ID for persons, Settlement client ID for orgs
-- party_attributes: JSONB with keys: work, person, business, identity, sub_info, legacy_ids, icm_profile, contractor_type, enrichment_status
CREATE TABLE party (
    id uuid NOT NULL,
    party_type character varying NOT NULL,
    legal_name character varying NOT NULL,
    status character varying NOT NULL,
    external_id character varying,
    party_attributes jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- xwalk_bridge
-- id_type values: 'CONTRACTOR_GUID', 'IC_ID', 'USER_NUMERIC_ID', 'ICP_TERMINAL_LOCATION_ID'
-- external_id: the OLD external system ID (e.g., OLD UAT contractor GUID)
-- party_id: the NEW OMS party.id
CREATE TABLE xwalk_bridge (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    id_type character varying NOT NULL,
    external_id character varying NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_relationship
-- relationship_type values: 'CONTRACTED_BY_CLIENT' (15627), 'WORKS_AT_LOCATION' (16013), 'MASTER_SUB_CONTRACTOR' (1916), 'LOCATION_OF_CLIENT' (174)
-- from_party_id: contractor (PERSON), to_party_id: client (ORGANIZATION)
-- relationship_details JSONB: ic_status (int), ic_type_id (int), contractor_type, data_source, enrichment_status
CREATE TABLE party_relationship (
    id uuid NOT NULL,
    from_party_id uuid NOT NULL,
    to_party_id uuid NOT NULL,
    relationship_type character varying NOT NULL,
    status character varying NOT NULL,
    effective_date date,
    end_date date,
    relationship_details jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_contact
-- contact_type values: 'EMAIL', 'PHONE_MOBILE', 'PHONE_HOME', 'PHONE_WORK'
CREATE TABLE party_contact (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    contact_type character varying NOT NULL,
    value character varying NOT NULL,
    status character varying NOT NULL,
    is_primary boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_vehicle
CREATE TABLE party_vehicle (
    id uuid NOT NULL,
    party_id uuid,
    vin character varying,
    make character varying,
    year integer,
    model character varying,
    vehicle_type character varying,
    gvw integer,
    gvw_class character varying,
    mileage character varying,
    garaging_state character varying,
    garaging_zip character varying,
    status character varying,
    vehicle_details jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

-- party_insurance
CREATE TABLE party_insurance (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    insured_id character varying NOT NULL,
    insured_id_source character varying NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_direct_deposit_change (change log, NOT current state)
CREATE TABLE party_direct_deposit_change (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    client_party_id uuid NOT NULL,
    current_account_type character varying,
    current_account_number character varying,
    current_routing_number character varying,
    current_country character varying,
    new_account_type character varying,
    new_account_number character varying,
    new_routing_number character varying,
    new_country character varying,
    is_tokenized boolean NOT NULL,
    plaid_token_id uuid,
    status character varying NOT NULL,
    request_channel character varying NOT NULL,
    verification_status character varying,
    verification_message text,
    auth_method character varying,
    rejected_reason character varying,
    requested_at timestamp with time zone NOT NULL,
    scheduled_change_at timestamp with time zone NOT NULL,
    processed_at timestamp with time zone,
    rejected_at timestamp with time zone,
    request_context jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_direct_deposit_access (lockout tracking)
CREATE TABLE party_direct_deposit_access (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    client_party_id uuid NOT NULL,
    attempts integer NOT NULL,
    is_locked boolean NOT NULL,
    locked_at timestamp with time zone,
    lock_expires_at timestamp with time zone,
    last_successful_attempt_at timestamp with time zone,
    last_failed_attempt_at timestamp with time zone,
    last_attempt_at timestamp with time zone NOT NULL,
    verification_status character varying,
    requires_mfa_on_next_attempt boolean NOT NULL,
    lockout_email_sent boolean NOT NULL,
    lockout_sms_sent boolean NOT NULL,
    access_context jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- document
CREATE TABLE document (
    id uuid NOT NULL,
    document_type_id uuid NOT NULL,
    name character varying,
    owner_type character varying NOT NULL,
    owner_id uuid,
    status character varying NOT NULL,
    mime_type character varying,
    effective_date date,
    expires_at timestamp with time zone,
    document_details jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- document_type
CREATE TABLE document_type (
    id uuid NOT NULL,
    code character varying NOT NULL,
    name character varying NOT NULL,
    description character varying,
    category character varying,
    is_active boolean NOT NULL,
    require_effective_date boolean NOT NULL,
    require_expiration_date boolean NOT NULL,
    require_action_date boolean NOT NULL,
    is_signable boolean NOT NULL,
    is_alternative_verification boolean NOT NULL,
    is_read_only boolean NOT NULL,
    source_stats jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

-- party_address
CREATE TABLE party_address (
    id uuid NOT NULL,
    party_id uuid NOT NULL,
    address_type character varying NOT NULL,
    line1 character varying,
    line2 character varying,
    city character varying,
    state_province character varying,
    postal_code character varying,
    country character varying NOT NULL,
    status character varying NOT NULL,
    is_primary boolean NOT NULL,
    effective_date date,
    end_date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
