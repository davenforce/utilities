create table "__EFMigrationsHistory"
(
    "MigrationId"    varchar(150) not null
        constraint "PK___EFMigrationsHistory"
            primary key,
    "ProductVersion" varchar(32)  not null
);

alter table "__EFMigrationsHistory"
    owner to oms_core_dbo_role;

grant delete, insert, select, update on "__EFMigrationsHistory" to oms_core_app_role;

grant select on "__EFMigrationsHistory" to oms_core_ro_role;

grant delete, insert, select, update on "__EFMigrationsHistory" to oms_core_rw_role;

grant delete, insert, select, update on "__EFMigrationsHistory" to oms_system_acct;

grant delete, insert, references, select, trigger, truncate, update on "__EFMigrationsHistory" to oms_etl_loader;

create table document_type_bkp
(
    id                          uuid                     not null,
    code                        varchar(50)              not null,
    name                        varchar(100)             not null,
    description                 varchar(500),
    category                    varchar(50),
    is_active                   boolean                  not null,
    require_effective_date      boolean                  not null,
    require_expiration_date     boolean                  not null,
    require_action_date         boolean                  not null,
    is_signable                 boolean                  not null,
    is_alternative_verification boolean                  not null,
    is_read_only                boolean                  not null,
    source_stats                jsonb,
    created_at                  timestamp with time zone not null,
    updated_at                  timestamp with time zone not null
);

alter table document_type_bkp
    owner to oms_core_dbo_role;

grant delete, insert, select, update on document_type_bkp to oms_core_app_role;

grant select on document_type_bkp to oms_core_ro_role;

grant delete, insert, select, update on document_type_bkp to oms_core_rw_role;

grant delete, insert, select, update on document_type_bkp to oms_system_acct;

grant delete, insert, references, select, trigger, truncate, update on document_type_bkp to oms_etl_loader;

create table eula
(
    id                 uuid                     not null,
    version            varchar(50)              not null,
    title              varchar(255)             not null,
    content            text                     not null,
    content_format     varchar(20)              not null,
    status             varchar(20)              not null,
    is_current         boolean                  not null,
    requires_signature boolean                  not null,
    effective_date     timestamp with time zone not null,
    expiration_date    timestamp with time zone,
    published_at       timestamp with time zone,
    retired_at         timestamp with time zone,
    eula_metadata      jsonb,
    created_at         timestamp with time zone not null,
    updated_at         timestamp with time zone not null
);

alter table eula
    owner to oms_core_dbo_role;

create index idx_eula_current_active
    on eula (is_current)
    where (is_current = true);

create index idx_eula_effective_date
    on eula (effective_date);

create index idx_eula_expiration_date
    on eula (expiration_date);

create index idx_eula_status
    on eula (status);

create unique index idx_eula_version
    on eula (version);

grant delete, insert, select, update on eula to oms_core_app_role;

grant select on eula to oms_core_ro_role;

grant delete, insert, select, update on eula to oms_core_rw_role;

grant delete, insert, select, update on eula to oms_system_acct;

grant delete, insert, references, select, trigger, truncate, update on eula to oms_etl_loader;

create table user_eula_acceptance
(
    id                      uuid                     not null,
    user_account_id         uuid                     not null,
    eula_id                 uuid                     not null,
    eula_version            varchar(50)              not null,
    status                  varchar(20)              not null,
    presented_at            timestamp with time zone,
    viewed_at               timestamp with time zone,
    started_at              timestamp with time zone,
    signed_at               timestamp with time zone,
    declined_at             timestamp with time zone,
    revoked_at              timestamp with time zone,
    time_spent_seconds      integer,
    scroll_depth_percentage numeric,
    signature_data          text,
    signature_hash          varchar(128),
    eula_content_hash       varchar(128),
    ip_address              varchar(45),
    user_agent              varchar(500),
    acceptance_method       varchar(20),
    acceptance_metadata     jsonb,
    created_at              timestamp with time zone not null,
    updated_at              timestamp with time zone not null
);

alter table user_eula_acceptance
    owner to oms_core_dbo_role;

create index idx_user_eula_accept_eula
    on user_eula_acceptance (eula_id);

create index idx_user_eula_accept_presented
    on user_eula_acceptance (presented_at);

create index idx_user_eula_accept_signed
    on user_eula_acceptance (signed_at);

create index idx_user_eula_accept_status
    on user_eula_acceptance (status);

create index idx_user_eula_accept_user
    on user_eula_acceptance (user_account_id);

create index idx_user_eula_accept_user_eula_status
    on user_eula_acceptance (user_account_id, eula_id, status);

create index idx_user_eula_accept_version
    on user_eula_acceptance (eula_version);

grant delete, insert, select, update on user_eula_acceptance to oms_core_app_role;

grant select on user_eula_acceptance to oms_core_ro_role;

grant delete, insert, select, update on user_eula_acceptance to oms_core_rw_role;

grant delete, insert, select, update on user_eula_acceptance to oms_system_acct;

grant delete, insert, references, select, trigger, truncate, update on user_eula_acceptance to oms_etl_loader;

create table contractor_guids_bkp
(
    id                uuid                                not null,
    last_name         varchar(100)                        not null,
    date_of_birth     date                                not null,
    government_id     varchar(100),
    country_code      char(3)                             not null,
    created_on        timestamp default CURRENT_TIMESTAMP not null,
    profile_photo_uri varchar(2000)
);

alter table contractor_guids_bkp
    owner to oms_core_dbo_role;

create index idx_contractor_guids_lookup
    on contractor_guids_bkp (last_name, date_of_birth, government_id, country_code);

grant delete, insert, select, update on contractor_guids_bkp to oms_core_app_role;

grant select on contractor_guids_bkp to oms_core_ro_role;

grant delete, insert, select, update on contractor_guids_bkp to oms_core_rw_role;

grant delete, insert, select, update on contractor_guids_bkp to oms_system_acct;

create table document_type
(
    id                          uuid                     not null
        constraint "PK_document_type"
            primary key,
    code                        varchar(50)              not null,
    name                        varchar(100)             not null,
    description                 varchar(500),
    category                    varchar(50),
    is_active                   boolean                  not null,
    require_effective_date      boolean                  not null,
    require_expiration_date     boolean                  not null,
    require_action_date         boolean                  not null,
    is_signable                 boolean                  not null,
    is_alternative_verification boolean                  not null,
    is_read_only                boolean                  not null,
    source_stats                jsonb,
    created_at                  timestamp with time zone not null,
    updated_at                  timestamp with time zone not null
);

alter table document_type
    owner to oms_core_dbo_role;

create index idx_document_type_active
    on document_type (is_active);

create index idx_document_type_category
    on document_type (category);

create index idx_document_type_code
    on document_type (code);

grant delete, insert, select, update on document_type to oms_core_app_role;

grant select on document_type to oms_core_ro_role;

grant delete, insert, select, update on document_type to oms_core_rw_role;

grant delete, insert, select, update on document_type to oms_system_acct;

grant delete, insert, select, update on document_type to oms_etl_loader;

create table party
(
    id               uuid                     not null
        constraint "PK_party"
            primary key,
    party_type       varchar(20)              not null,
    legal_name       varchar(500)             not null,
    status           varchar(20)              not null,
    external_id      varchar(255),
    party_attributes jsonb,
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null
);

alter table party
    owner to oms_core_dbo_role;

create index idx_party_external_id
    on party (external_id);

create index idx_party_status
    on party (status);

create index idx_party_type
    on party (party_type);

create index idx_party_subtype
    on party ((party_attributes ->> 'party_subtype'::text));

create index idx_party_person_last_name
    on party (((party_attributes -> 'person'::text) ->> 'last_name'::text))
    where ((party_type)::text = 'PERSON'::text);

create index idx_party_person_first_name
    on party (((party_attributes -> 'person'::text) ->> 'first_name'::text))
    where ((party_type)::text = 'PERSON'::text);

create index idx_party_ssn_last4
    on party (((party_attributes -> 'identity'::text) ->> 'ssn_last4'::text))
    where ((party_type)::text = 'PERSON'::text);

create index idx_party_location_client_id
    on party (((party_attributes -> 'location'::text) ->> 'client_id'::text))
    where ((party_attributes ->> 'party_subtype'::text) = 'LOCATION'::text);

create index idx_party_attributes_gin
    on party using gin (party_attributes);

grant delete, insert, select, update on party to oms_core_app_role;

grant select on party to oms_core_ro_role;

grant delete, insert, select, update on party to oms_core_rw_role;

grant delete, insert, select, update on party to oms_system_acct;

grant delete, insert, select, update on party to oms_etl_loader;

create table document
(
    id               uuid                     not null
        constraint "PK_document"
            primary key,
    document_type_id uuid                     not null
        constraint "FK_document_document_type_document_type_id"
            references document_type
            on delete restrict,
    name             varchar(500),
    owner_type       varchar(20)              not null,
    owner_id         uuid,
    status           varchar(50)              not null,
    mime_type        varchar(100),
    effective_date   date,
    expires_at       timestamp with time zone,
    document_details jsonb,
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null
);

alter table document
    owner to oms_core_dbo_role;

create index idx_document_effective
    on document (effective_date);

create index idx_document_expires
    on document (expires_at);

create index idx_document_owner
    on document (owner_type, owner_id);

create index idx_document_status
    on document (status);

create index idx_document_type
    on document (document_type_id);

grant delete, insert, select, update on document to oms_core_app_role;

grant select on document to oms_core_ro_role;

grant delete, insert, select, update on document to oms_core_rw_role;

grant delete, insert, select, update on document to oms_system_acct;

grant delete, insert, select, update on document to oms_etl_loader;

create table enrollment_package
(
    id                          uuid                     not null
        constraint "PK_enrollment_package"
            primary key,
    owner_party_id              uuid
        constraint "FK_enrollment_package_party_owner_party_id"
            references party
            on delete set null,
    name                        varchar(255)             not null,
    description                 varchar(500),
    package_type                varchar(50)              not null,
    status                      varchar(20)              not null,
    contract_type               varchar(50),
    contract_role               varchar(50),
    tax_type                    varchar(20),
    expiration_days             integer,
    notification_target         varchar(255),
    allow_subcontractor_invites boolean                  not null,
    auto_create_contract        boolean                  not null,
    tags                        text,
    package_settings            jsonb,
    created_at                  timestamp with time zone not null,
    updated_at                  timestamp with time zone not null
);

alter table enrollment_package
    owner to oms_core_dbo_role;

create index idx_enr_package_owner
    on enrollment_package (owner_party_id);

create index idx_enr_package_status
    on enrollment_package (status);

create index idx_enr_package_type
    on enrollment_package (package_type);

grant delete, insert, select, update on enrollment_package to oms_core_app_role;

grant select on enrollment_package to oms_core_ro_role;

grant delete, insert, select, update on enrollment_package to oms_core_rw_role;

grant delete, insert, select, update on enrollment_package to oms_system_acct;

grant delete, insert, select, update on enrollment_package to oms_etl_loader;

create table party_address
(
    id             uuid                     not null
        constraint "PK_party_address"
            primary key,
    party_id       uuid                     not null
        constraint "FK_party_address_party_party_id"
            references party
            on delete cascade,
    address_type   varchar(50)              not null,
    line1          varchar(255),
    line2          varchar(255),
    city           varchar(100),
    state_province varchar(100),
    postal_code    varchar(20),
    country        varchar(10)              not null,
    status         varchar(20)              not null,
    is_primary     boolean                  not null,
    effective_date date,
    end_date       date,
    created_at     timestamp with time zone not null,
    updated_at     timestamp with time zone not null
);

alter table party_address
    owner to oms_core_dbo_role;

create index idx_party_address_party
    on party_address (party_id);

create index idx_party_address_primary
    on party_address (party_id, is_primary)
    where (is_primary = true);

create index idx_party_address_type
    on party_address (address_type);

grant delete, insert, select, update on party_address to oms_core_app_role;

grant select on party_address to oms_core_ro_role;

grant delete, insert, select, update on party_address to oms_core_rw_role;

grant delete, insert, select, update on party_address to oms_system_acct;

grant delete, insert, select, update on party_address to oms_etl_loader;

create table party_contact
(
    id           uuid                     not null
        constraint "PK_party_contact"
            primary key,
    party_id     uuid                     not null
        constraint "FK_party_contact_party_party_id"
            references party
            on delete cascade,
    contact_type varchar(50)              not null,
    value        varchar(255)             not null,
    status       varchar(20)              not null,
    is_primary   boolean                  not null,
    created_at   timestamp with time zone not null,
    updated_at   timestamp with time zone not null
);

alter table party_contact
    owner to oms_core_dbo_role;

create index idx_party_contact_party
    on party_contact (party_id);

create index idx_party_contact_primary
    on party_contact (party_id, is_primary)
    where (is_primary = true);

create index idx_party_contact_type
    on party_contact (contact_type);

grant delete, insert, select, update on party_contact to oms_core_app_role;

grant select on party_contact to oms_core_ro_role;

grant delete, insert, select, update on party_contact to oms_core_rw_role;

grant delete, insert, select, update on party_contact to oms_system_acct;

grant delete, insert, select, update on party_contact to oms_etl_loader;

create table party_relationship
(
    id                   uuid                     not null
        constraint "PK_party_relationship"
            primary key,
    from_party_id        uuid                     not null
        constraint "FK_party_relationship_party_from_party_id"
            references party
            on delete restrict,
    to_party_id          uuid                     not null
        constraint "FK_party_relationship_party_to_party_id"
            references party
            on delete restrict,
    relationship_type    varchar(50)              not null,
    status               varchar(20)              not null,
    effective_date       date,
    end_date             date,
    relationship_details jsonb,
    created_at           timestamp with time zone not null,
    updated_at           timestamp with time zone not null
);

alter table party_relationship
    owner to oms_core_dbo_role;

create index idx_party_rel_from
    on party_relationship (from_party_id);

create index idx_party_rel_status
    on party_relationship (status);

create index idx_party_rel_to
    on party_relationship (to_party_id);

create index idx_party_rel_type
    on party_relationship (relationship_type);

grant delete, insert, select, update on party_relationship to oms_core_app_role;

grant select on party_relationship to oms_core_ro_role;

grant delete, insert, select, update on party_relationship to oms_core_rw_role;

grant delete, insert, select, update on party_relationship to oms_system_acct;

grant delete, insert, select, update on party_relationship to oms_etl_loader;

create table user_account
(
    id               uuid                     not null
        constraint "PK_user_account"
            primary key,
    party_id         uuid
        constraint "FK_user_account_party_party_id"
            references party
            on delete set null,
    username         varchar(255),
    email            varchar(255),
    status           varchar(20)              not null,
    role             varchar(50),
    last_login_at    timestamp with time zone,
    last_activity_at timestamp with time zone,
    user_profile     jsonb,
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null,
    auth0_sub        varchar(255)
);

alter table user_account
    owner to oms_core_dbo_role;

create index idx_user_account_email
    on user_account (email);

create index idx_user_account_party
    on user_account (party_id);

create index idx_user_account_role
    on user_account (role);

create index idx_user_account_status
    on user_account (status);

create index idx_user_account_username
    on user_account (username);

create unique index idx_user_account_auth0_sub
    on user_account (auth0_sub)
    where (auth0_sub IS NOT NULL);

grant delete, insert, select, update on user_account to oms_core_app_role;

grant select on user_account to oms_core_ro_role;

grant delete, insert, select, update on user_account to oms_core_rw_role;

grant delete, insert, select, update on user_account to oms_system_acct;

grant delete, insert, select, update on user_account to oms_etl_loader;

create table invitation
(
    id                 uuid                     not null
        constraint "PK_invitation"
            primary key,
    code               varchar(100)             not null,
    package_id         uuid
        constraint "FK_invitation_enrollment_package_package_id"
            references enrollment_package
            on delete set null,
    client_party_id    uuid,
    client_location_id uuid,
    label              varchar(255),
    max_usages         integer,
    status             varchar(20)              not null,
    expires_at         timestamp with time zone,
    usage_stats        jsonb,
    created_at         timestamp with time zone not null,
    updated_at         timestamp with time zone not null
);

alter table invitation
    owner to oms_core_dbo_role;

create index idx_activation_code_client
    on invitation (client_party_id);

create index idx_activation_code_code
    on invitation (code);

create index idx_activation_code_package
    on invitation (package_id);

create index idx_activation_code_status
    on invitation (status);

grant delete, insert, select, update on invitation to oms_core_app_role;

grant select on invitation to oms_core_ro_role;

grant delete, insert, select, update on invitation to oms_core_rw_role;

grant delete, insert, select, update on invitation to oms_system_acct;

grant delete, insert, select, update on invitation to oms_etl_loader;

create table enrollment_package_config
(
    id                      uuid                     not null
        constraint "PK_enrollment_package_config"
            primary key,
    package_id              uuid                     not null
        constraint "FK_enrollment_package_config_enrollment_package_package_id"
            references enrollment_package
            on delete cascade,
    config_version          integer,
    is_active               boolean                  not null,
    workflow_config         jsonb,
    document_config         jsonb,
    insurance_config        jsonb,
    background_check_config jsonb,
    approval_config         jsonb,
    contract_config         jsonb,
    custom_settings         jsonb,
    config_context          jsonb,
    created_at              timestamp with time zone not null,
    updated_at              timestamp with time zone not null
);

alter table enrollment_package_config
    owner to oms_core_dbo_role;

create index idx_epc_active
    on enrollment_package_config (is_active);

create index idx_epc_package
    on enrollment_package_config (package_id);

create index idx_epc_version
    on enrollment_package_config (package_id, config_version);

grant delete, insert, select, update on enrollment_package_config to oms_core_app_role;

grant select on enrollment_package_config to oms_core_ro_role;

grant delete, insert, select, update on enrollment_package_config to oms_core_rw_role;

grant delete, insert, select, update on enrollment_package_config to oms_system_acct;

grant delete, insert, select, update on enrollment_package_config to oms_etl_loader;

create table enrollment
(
    id                  uuid                     not null
        constraint "PK_enrollment"
            primary key,
    contractor_party_id uuid                     not null
        constraint "FK_enrollment_party_contractor_party_id"
            references party
            on delete restrict,
    client_party_id     uuid                     not null
        constraint "FK_enrollment_party_client_party_id"
            references party
            on delete restrict,
    client_location_id  uuid,
    package_id          uuid
        constraint "FK_enrollment_enrollment_package_package_id"
            references enrollment_package
            on delete set null,
    package_config_id   uuid
        constraint "FK_enrollment_enrollment_package_config_package_config_id"
            references enrollment_package_config
            on delete set null,
    activation_code_id  uuid,
    role_type           varchar(50),
    status              varchar(30)              not null,
    current_step        integer,
    step_total          integer,
    workflow_path       varchar(50),
    is_test             boolean                  not null,
    started_at          timestamp with time zone,
    last_accessed_at    timestamp with time zone,
    completed_at        timestamp with time zone,
    enrollment_data     jsonb,
    created_at          timestamp with time zone not null,
    updated_at          timestamp with time zone not null
);

alter table enrollment
    owner to oms_core_dbo_role;

create index idx_enrollment_client
    on enrollment (client_party_id);

create index idx_enrollment_completed
    on enrollment (completed_at);

create index idx_enrollment_contractor
    on enrollment (contractor_party_id);

create index idx_enrollment_location
    on enrollment (client_location_id);

create index idx_enrollment_package
    on enrollment (package_id);

create index idx_enrollment_started
    on enrollment (started_at);

create index idx_enrollment_status
    on enrollment (status);

create index "IX_enrollment_package_config_id"
    on enrollment (package_config_id);

grant delete, insert, select, update on enrollment to oms_core_app_role;

grant select on enrollment to oms_core_ro_role;

grant delete, insert, select, update on enrollment to oms_core_rw_role;

grant delete, insert, select, update on enrollment to oms_system_acct;

grant delete, insert, select, update on enrollment to oms_etl_loader;

create table contract
(
    id               uuid                     not null
        constraint "PK_contract"
            primary key,
    enrollment_id    uuid
        constraint "FK_contract_enrollment_enrollment_id"
            references enrollment
            on delete set null,
    contract_type    varchar(50)              not null,
    status           varchar(20)              not null,
    effective_date   date,
    termination_date date,
    contract_details jsonb,
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null
);

alter table contract
    owner to oms_core_dbo_role;

create index idx_contract_effective
    on contract (effective_date);

create index idx_contract_enrollment
    on contract (enrollment_id);

create index idx_contract_status
    on contract (status);

create index idx_contract_termination
    on contract (termination_date);

grant delete, insert, select, update on contract to oms_core_app_role;

grant select on contract to oms_core_ro_role;

grant delete, insert, select, update on contract to oms_core_rw_role;

grant delete, insert, select, update on contract to oms_system_acct;

grant delete, insert, select, update on contract to oms_etl_loader;

create table enrollment_document_status
(
    id               uuid                     not null
        constraint "PK_enrollment_document_status"
            primary key,
    enrollment_id    uuid                     not null
        constraint "FK_enrollment_document_status_enrollment_enrollment_id"
            references enrollment
            on delete cascade,
    document_type_id uuid
        constraint "FK_enrollment_document_status_document_type_document_type_id"
            references document_type
            on delete restrict,
    status           varchar(20)              not null,
    approver_type    varchar(20),
    reviewed_by      uuid,
    reviewed_at      timestamp with time zone,
    review_notes     text,
    approval_details jsonb,
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null
);

alter table enrollment_document_status
    owner to oms_core_dbo_role;

create index idx_eds_approver
    on enrollment_document_status (approver_type);

create index idx_eds_doc_type
    on enrollment_document_status (document_type_id);

create index idx_eds_enrollment
    on enrollment_document_status (enrollment_id);

create index idx_eds_status
    on enrollment_document_status (status);

grant delete, insert, select, update on enrollment_document_status to oms_core_app_role;

grant select on enrollment_document_status to oms_core_ro_role;

grant delete, insert, select, update on enrollment_document_status to oms_core_rw_role;

grant delete, insert, select, update on enrollment_document_status to oms_system_acct;

grant delete, insert, select, update on enrollment_document_status to oms_etl_loader;

create table enrollment_event
(
    id            uuid                     not null
        constraint "PK_enrollment_event"
            primary key,
    enrollment_id uuid                     not null
        constraint "FK_enrollment_event_enrollment_enrollment_id"
            references enrollment
            on delete cascade,
    event_type    varchar(50)              not null,
    event_at      timestamp with time zone not null,
    step_number   integer,
    actor_type    varchar(20),
    actor_id      uuid,
    event_data    jsonb,
    created_at    timestamp with time zone not null,
    updated_at    timestamp with time zone not null
);

alter table enrollment_event
    owner to oms_core_dbo_role;

create index idx_enr_event_actor
    on enrollment_event (actor_id);

create index idx_enr_event_at
    on enrollment_event (event_at);

create index idx_enr_event_enrollment
    on enrollment_event (enrollment_id);

create index idx_enr_event_type
    on enrollment_event (event_type);

grant delete, insert, select, update on enrollment_event to oms_core_app_role;

grant select on enrollment_event to oms_core_ro_role;

grant delete, insert, select, update on enrollment_event to oms_core_rw_role;

grant delete, insert, select, update on enrollment_event to oms_system_acct;

grant delete, insert, select, update on enrollment_event to oms_etl_loader;

create table contract_event
(
    id           uuid                     not null
        constraint "PK_contract_event"
            primary key,
    contract_id  uuid                     not null
        constraint "FK_contract_event_contract_contract_id"
            references contract
            on delete cascade,
    event_type   varchar(50)              not null,
    event_at     timestamp with time zone not null,
    performed_by uuid,
    actor_type   varchar(20),
    event_data   jsonb,
    created_at   timestamp with time zone not null,
    updated_at   timestamp with time zone not null
);

alter table contract_event
    owner to oms_core_dbo_role;

create index idx_contract_event_at
    on contract_event (event_at);

create index idx_contract_event_contract
    on contract_event (contract_id);

create index idx_contract_event_type
    on contract_event (event_type);

grant delete, insert, select, update on contract_event to oms_core_app_role;

grant select on contract_event to oms_core_ro_role;

grant delete, insert, select, update on contract_event to oms_core_rw_role;

grant delete, insert, select, update on contract_event to oms_system_acct;

grant delete, insert, select, update on contract_event to oms_etl_loader;

create table contract_party
(
    id                uuid                     not null
        constraint "PK_contract_party"
            primary key,
    contract_id       uuid                     not null
        constraint "FK_contract_party_contract_contract_id"
            references contract
            on delete cascade,
    party_id          uuid                     not null
        constraint "FK_contract_party_party_party_id"
            references party
            on delete restrict,
    role_type         varchar(50)              not null,
    is_signatory      boolean                  not null,
    signed_at         timestamp with time zone,
    signature_details jsonb,
    created_at        timestamp with time zone not null,
    updated_at        timestamp with time zone not null
);

alter table contract_party
    owner to oms_core_dbo_role;

create index idx_contract_party_contract
    on contract_party (contract_id);

create index idx_contract_party_party
    on contract_party (party_id);

create index idx_contract_party_role
    on contract_party (role_type);

grant delete, insert, select, update on contract_party to oms_core_app_role;

grant select on contract_party to oms_core_ro_role;

grant delete, insert, select, update on contract_party to oms_core_rw_role;

grant delete, insert, select, update on contract_party to oms_system_acct;

grant delete, insert, select, update on contract_party to oms_etl_loader;

create table migration_stats
(
    id              uuid                     not null
        constraint "PK_migration_stats"
            primary key,
    migration_batch varchar(100)             not null,
    client_name     varchar(255)             not null,
    icm_guid        uuid,
    icp_client_id   integer,
    migrated_at     timestamp with time zone,
    migrated_by     varchar(100),
    status          varchar(20)              not null,
    pre_counts      jsonb                    not null,
    post_counts     jsonb                    not null,
    variance        jsonb,
    linkage_stats   jsonb,
    review_items    jsonb,
    notes           text,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table migration_stats
    owner to oms_core_dbo_role;

grant delete, insert, select, update on migration_stats to oms_core_app_role;

grant select on migration_stats to oms_core_ro_role;

grant delete, insert, select, update on migration_stats to oms_core_rw_role;

grant delete, insert, select, update on migration_stats to oms_system_acct;

create table migration_xwalk_direct
(
    id              uuid                     not null
        constraint "PK_migration_xwalk_direct"
            primary key,
    target_table    varchar(50)              not null,
    target_id       uuid                     not null,
    source_table    varchar(100)             not null,
    source_id       varchar(255)             not null,
    migration_batch varchar(100)             not null,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table migration_xwalk_direct
    owner to oms_core_dbo_role;

grant delete, insert, select, update on migration_xwalk_direct to oms_core_app_role;

grant select on migration_xwalk_direct to oms_core_ro_role;

grant delete, insert, select, update on migration_xwalk_direct to oms_core_rw_role;

grant delete, insert, select, update on migration_xwalk_direct to oms_system_acct;

create table migration_xwalk_composite
(
    id                uuid                     not null
        constraint "PK_migration_xwalk_composite"
            primary key,
    target_table      varchar(50)              not null,
    target_id         uuid                     not null,
    source_table      varchar(100)             not null,
    source_key_values jsonb                    not null,
    migration_batch   varchar(100)             not null,
    created_at        timestamp with time zone not null,
    updated_at        timestamp with time zone not null
);

alter table migration_xwalk_composite
    owner to oms_core_dbo_role;

grant delete, insert, select, update on migration_xwalk_composite to oms_core_app_role;

grant select on migration_xwalk_composite to oms_core_ro_role;

grant delete, insert, select, update on migration_xwalk_composite to oms_core_rw_role;

grant delete, insert, select, update on migration_xwalk_composite to oms_system_acct;

create table xwalk_bridge
(
    id          uuid                     not null
        constraint "PK_xwalk_bridge"
            primary key,
    party_id    uuid                     not null
        constraint "FK_xwalk_bridge_party_party_id"
            references party
            on delete cascade,
    id_type     varchar(50)              not null,
    external_id varchar(255)             not null,
    created_at  timestamp with time zone not null,
    updated_at  timestamp with time zone not null,
    unique (party_id, id_type)
);

alter table xwalk_bridge
    owner to oms_core_dbo_role;

create index "IX_xwalk_bridge_party_id"
    on xwalk_bridge (party_id);

create index idx_xwalk_bridge_lookup
    on xwalk_bridge (id_type, external_id);

grant delete, insert, select, update on xwalk_bridge to oms_core_app_role;

grant select on xwalk_bridge to oms_core_ro_role;

grant delete, insert, select, update on xwalk_bridge to oms_core_rw_role;

grant delete, insert, select, update on xwalk_bridge to oms_system_acct;

grant delete, insert, select, update on xwalk_bridge to oms_etl_loader;

create table team
(
    id              uuid                     not null
        constraint "PK_team"
            primary key,
    client_party_id uuid                     not null
        constraint "FK_team_party_client_party_id"
            references party
            on delete restrict,
    name            varchar(255)             not null,
    description     text,
    status          varchar(20)              not null,
    team_details    jsonb,
    created_by      uuid                     not null
        constraint "FK_team_user_account_created_by"
            references user_account
            on delete restrict,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table team
    owner to oms_core_dbo_role;

create index idx_team_created_by
    on team (created_by);

create index idx_team_client
    on team (client_party_id, status);

grant delete, insert, select, update on team to oms_core_app_role;

grant select on team to oms_core_ro_role;

grant delete, insert, select, update on team to oms_core_rw_role;

grant delete, insert, select, update on team to oms_system_acct;

grant delete, insert, select, update on team to oms_etl_loader;

create table team_location
(
    id                uuid                     not null
        constraint "PK_team_location"
            primary key,
    team_id           uuid                     not null
        constraint "FK_team_location_team_team_id"
            references team
            on delete cascade,
    location_party_id uuid                     not null
        constraint "FK_team_location_party_location_party_id"
            references party
            on delete restrict,
    added_by          uuid                     not null
        constraint "FK_team_location_user_account_added_by"
            references user_account
            on delete restrict,
    removed_at        timestamp with time zone,
    removed_by        uuid
        constraint "FK_team_location_user_account_removed_by"
            references user_account
            on delete restrict,
    created_at        timestamp with time zone not null,
    updated_at        timestamp with time zone not null
);

alter table team_location
    owner to oms_core_dbo_role;

create index idx_team_location_party
    on team_location (location_party_id);

create index idx_team_location_removed
    on team_location (removed_at);

create index "IX_team_location_added_by"
    on team_location (added_by);

create index "IX_team_location_removed_by"
    on team_location (removed_by);

create unique index uq_team_location_active
    on team_location (team_id, location_party_id)
    where (removed_at IS NULL);

create index idx_team_location_active
    on team_location (team_id)
    where (removed_at IS NULL);

grant delete, insert, select, update on team_location to oms_core_app_role;

grant select on team_location to oms_core_ro_role;

grant delete, insert, select, update on team_location to oms_core_rw_role;

grant delete, insert, select, update on team_location to oms_system_acct;

grant delete, insert, select, update on team_location to oms_etl_loader;

create table team_member
(
    id              uuid                     not null
        constraint "PK_team_member"
            primary key,
    team_id         uuid                     not null
        constraint "FK_team_member_team_team_id"
            references team
            on delete cascade,
    user_account_id uuid                     not null
        constraint "FK_team_member_user_account_user_account_id"
            references user_account
            on delete restrict,
    role            varchar(50)              not null,
    added_by        uuid                     not null
        constraint "FK_team_member_user_account_added_by"
            references user_account
            on delete restrict,
    removed_at      timestamp with time zone,
    removed_by      uuid
        constraint "FK_team_member_user_account_removed_by"
            references user_account
            on delete restrict,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table team_member
    owner to oms_core_dbo_role;

create index idx_team_member_removed
    on team_member (removed_at);

create index idx_team_member_role
    on team_member (role);

create index "IX_team_member_added_by"
    on team_member (added_by);

create index "IX_team_member_removed_by"
    on team_member (removed_by);

create unique index uq_team_member_active
    on team_member (team_id, user_account_id)
    where (removed_at IS NULL);

create index idx_team_member_active
    on team_member (user_account_id)
    where (removed_at IS NULL);

create index idx_team_member_team_active
    on team_member (team_id)
    where (removed_at IS NULL);

create index idx_team_member_history
    on team_member (team_id asc, created_at desc);

grant delete, insert, select, update on team_member to oms_core_app_role;

grant select on team_member to oms_core_ro_role;

grant delete, insert, select, update on team_member to oms_core_rw_role;

grant delete, insert, select, update on team_member to oms_system_acct;

grant delete, insert, select, update on team_member to oms_etl_loader;

create table team_notification
(
    id                uuid                     not null
        constraint "PK_team_notification"
            primary key,
    team_id           uuid                     not null
        constraint "FK_team_notification_team_team_id"
            references team
            on delete cascade,
    notification_type varchar(50)              not null,
    trigger_event     varchar(100)             not null,
    config            jsonb,
    is_active         boolean                  not null,
    created_by        uuid                     not null
        constraint "FK_team_notification_user_account_created_by"
            references user_account
            on delete restrict,
    created_at        timestamp with time zone not null,
    updated_at        timestamp with time zone not null
);

alter table team_notification
    owner to oms_core_dbo_role;

create index idx_team_notification_active
    on team_notification (is_active);

create index idx_team_notification_created_by
    on team_notification (created_by);

create index idx_team_notification_team
    on team_notification (team_id);

create index idx_team_notification_trigger
    on team_notification (trigger_event);

create index idx_team_notification_type
    on team_notification (notification_type);

create unique index uq_team_notification_active
    on team_notification (team_id, trigger_event, notification_type)
    where (is_active = true);

grant delete, insert, select, update on team_notification to oms_core_app_role;

grant select on team_notification to oms_core_ro_role;

grant delete, insert, select, update on team_notification to oms_core_rw_role;

grant delete, insert, select, update on team_notification to oms_system_acct;

grant delete, insert, select, update on team_notification to oms_etl_loader;

create table task
(
    id              uuid                     not null
        constraint "PK_task"
            primary key,
    client_party_id uuid                     not null
        constraint "FK_task_party_client_party_id"
            references party
            on delete restrict,
    category        varchar(100)             not null,
    priority        varchar(20)              not null,
    status          varchar(50)              not null,
    title           varchar(255)             not null,
    description     text,
    assigned_to     uuid
        constraint "FK_task_user_account_assigned_to"
            references user_account
            on delete set null,
    completed_at    timestamp with time zone,
    task_details    jsonb,
    created_by      uuid                     not null
        constraint "FK_task_user_account_created_by"
            references user_account
            on delete restrict,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table task
    owner to oms_core_dbo_role;

create index idx_task_category
    on task (category);

create index idx_task_completed_at
    on task (completed_at);

create index idx_task_created_by
    on task (created_by);

create index idx_task_user_queue
    on task (client_party_id, assigned_to, status);

create index idx_task_unassigned
    on task (client_party_id, (
        CASE priority
            WHEN 'URGENT'::text THEN 1
            WHEN 'HIGH'::text THEN 2
            WHEN 'MEDIUM'::text THEN 3
            WHEN 'LOW'::text THEN 4
            ELSE NULL::integer
            END))
    where ((assigned_to IS NULL) AND ((status)::text <> 'COMPLETE'::text));

create index idx_task_my_queue
    on task (assigned_to, client_party_id, (
        CASE priority
            WHEN 'URGENT'::text THEN 1
            WHEN 'HIGH'::text THEN 2
            WHEN 'MEDIUM'::text THEN 3
            WHEN 'LOW'::text THEN 4
            ELSE NULL::integer
            END))
    where ((status)::text <> 'COMPLETE'::text);

grant delete, insert, select, update on task to oms_core_app_role;

grant select on task to oms_core_ro_role;

grant delete, insert, select, update on task to oms_core_rw_role;

grant delete, insert, select, update on task to oms_system_acct;

grant delete, insert, select, update on task to oms_etl_loader;

create table note
(
    id              uuid                     not null
        constraint "PK_note"
            primary key,
    note_id         uuid                     not null,
    version         integer                  not null,
    client_party_id uuid                     not null
        constraint "FK_note_party_client_party_id"
            references party
            on delete restrict,
    owner_type      varchar(50)              not null,
    owner_id        uuid                     not null,
    action          varchar(20)              not null,
    title           varchar(255),
    body            text,
    visibility      varchar(50)              not null,
    is_latest       boolean                  not null,
    performed_by    uuid                     not null
        constraint "FK_note_user_account_performed_by"
            references user_account
            on delete restrict,
    performed_at    timestamp with time zone not null,
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table note
    owner to oms_core_dbo_role;

create index idx_note_owner
    on note (owner_type, owner_id);

create index idx_note_performed_at
    on note (performed_at);

create index idx_note_performed_by
    on note (performed_by);

create index idx_note_visibility
    on note (visibility);

create unique index uq_note_note_id_version
    on note (note_id, version);

create index idx_note_current
    on note (owner_type, owner_id, client_party_id)
    where ((is_latest = true) AND ((action)::text <> 'DELETED'::text));

create index idx_note_history
    on note (note_id, version);

create index idx_note_client
    on note (client_party_id asc, performed_at desc);

create trigger trg_note_version_control
    before insert
    on note
    for each row
execute procedure fn_note_version_control();

create trigger trg_note_immutable
    before update or delete
    on note
    for each row
execute procedure fn_note_immutable();

grant delete, insert, select, update on note to oms_core_app_role;

grant select on note to oms_core_ro_role;

grant delete, insert, select, update on note to oms_core_rw_role;

grant delete, insert, select, update on note to oms_system_acct;

grant insert, select on note to oms_etl_loader;

create table party_vehicle
(
    id              uuid not null
        constraint "PK_party_vehicle"
            primary key,
    party_id        uuid
        constraint "FK_party_vehicle_party_party_id"
            references party
            on delete cascade,
    vin             varchar(17),
    make            varchar(100),
    year            integer,
    model           varchar(100),
    vehicle_type    varchar(100),
    gvw             integer,
    gvw_class       varchar(20),
    mileage         varchar(50),
    garaging_state  varchar(100),
    garaging_zip    varchar(10),
    status          varchar(20),
    vehicle_details jsonb,
    created_at      timestamp with time zone,
    updated_at      timestamp with time zone,
    constraint uq_party_vehicle_party_vin
        unique (party_id, vin)
);

alter table party_vehicle
    owner to oms_core_dbo_role;

create table enrollment_vehicle
(
    id                uuid                     not null
        constraint "PK_enrollment_vehicle"
            primary key,
    enrollment_id     uuid                     not null
        constraint "FK_enrollment_vehicle_enrollment_enrollment_id"
            references enrollment
            on delete cascade,
    party_vehicle_id  uuid                     not null
        constraint "FK_enrollment_vehicle_party_vehicle_party_vehicle_id"
            references party_vehicle
            on delete cascade,
    is_primary        boolean                  not null,
    source_field_name varchar(100),
    created_at        timestamp with time zone not null,
    updated_at        timestamp with time zone not null
);

alter table enrollment_vehicle
    owner to oms_core_dbo_role;

create index "IX_enrollment_vehicle_enrollment_id"
    on enrollment_vehicle (enrollment_id);

create index "IX_enrollment_vehicle_party_vehicle_id"
    on enrollment_vehicle (party_vehicle_id);

create index idx_enr_vehicle_primary
    on enrollment_vehicle (enrollment_id, is_primary)
    where (is_primary = true);

grant delete, insert, select, update on enrollment_vehicle to oms_core_app_role;

grant select on enrollment_vehicle to oms_core_ro_role;

grant delete, insert, select, update on enrollment_vehicle to oms_core_rw_role;

grant delete, insert, select, update on enrollment_vehicle to oms_system_acct;

grant delete, insert, select, update on enrollment_vehicle to oms_etl_loader;

create index "IX_party_vehicle_party_id"
    on party_vehicle (party_id);

create index idx_party_vehicle_vin
    on party_vehicle (vin);

create index idx_party_vehicle_status
    on party_vehicle (status);

create index idx_party_vehicle_gvw_class
    on party_vehicle (gvw_class);

grant delete, insert, select, update on party_vehicle to oms_core_app_role;

grant select on party_vehicle to oms_core_ro_role;

grant delete, insert, select, update on party_vehicle to oms_core_rw_role;

grant delete, insert, select, update on party_vehicle to oms_system_acct;

grant delete, insert, select, update on party_vehicle to oms_etl_loader;

create table permission
(
    id               uuid                     not null
        constraint "PK_permission"
            primary key,
    name             varchar(255)             not null,
    description      varchar(1000),
    auth0_identifier varchar(500),
    created_at       timestamp with time zone not null,
    updated_at       timestamp with time zone not null
);

alter table permission
    owner to oms_core_dbo_role;

create unique index idx_permission_name
    on permission (name);

grant delete, insert, select, update on permission to oms_core_app_role;

grant select on permission to oms_core_ro_role;

grant delete, insert, select, update on permission to oms_core_rw_role;

grant delete, insert, select, update on permission to oms_system_acct;

create table role
(
    id          uuid                     not null
        constraint "PK_role"
            primary key,
    name        varchar(255)             not null,
    description varchar(1000),
    auth0_id    varchar(255),
    created_at  timestamp with time zone not null,
    updated_at  timestamp with time zone not null
);

alter table role
    owner to oms_core_dbo_role;

create unique index idx_role_auth0_id
    on role (auth0_id)
    where (auth0_id IS NOT NULL);

create unique index idx_role_name
    on role (name);

grant delete, insert, select, update on role to oms_core_app_role;

grant select on role to oms_core_ro_role;

grant delete, insert, select, update on role to oms_core_rw_role;

grant delete, insert, select, update on role to oms_system_acct;

create table user_permission
(
    id              uuid                     not null
        constraint "PK_user_permission"
            primary key,
    user_account_id uuid                     not null
        constraint "FK_user_permission_user_account_user_account_id"
            references user_account
            on delete cascade,
    permission_id   uuid                     not null
        constraint "FK_user_permission_permission_permission_id"
            references permission
            on delete cascade,
    assigned_by     varchar(255),
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table user_permission
    owner to oms_core_dbo_role;

create index idx_user_permission_permission
    on user_permission (permission_id);

create unique index idx_user_permission_unique
    on user_permission (user_account_id, permission_id);

create index idx_user_permission_user
    on user_permission (user_account_id);

grant delete, insert, select, update on user_permission to oms_core_app_role;

grant select on user_permission to oms_core_ro_role;

grant delete, insert, select, update on user_permission to oms_core_rw_role;

grant delete, insert, select, update on user_permission to oms_system_acct;

create table role_permission
(
    id            uuid                     not null
        constraint "PK_role_permission"
            primary key,
    role_id       uuid                     not null
        constraint "FK_role_permission_role_role_id"
            references role
            on delete cascade,
    permission_id uuid                     not null
        constraint "FK_role_permission_permission_permission_id"
            references permission
            on delete cascade,
    created_at    timestamp with time zone not null,
    updated_at    timestamp with time zone not null
);

alter table role_permission
    owner to oms_core_dbo_role;

create index idx_role_permission_permission
    on role_permission (permission_id);

create index idx_role_permission_role
    on role_permission (role_id);

create unique index idx_role_permission_unique
    on role_permission (role_id, permission_id);

grant delete, insert, select, update on role_permission to oms_core_app_role;

grant select on role_permission to oms_core_ro_role;

grant delete, insert, select, update on role_permission to oms_core_rw_role;

grant delete, insert, select, update on role_permission to oms_system_acct;

create table user_role
(
    id              uuid                     not null
        constraint "PK_user_role"
            primary key,
    user_account_id uuid                     not null
        constraint "FK_user_role_user_account_user_account_id"
            references user_account
            on delete cascade,
    role_id         uuid                     not null
        constraint "FK_user_role_role_role_id"
            references role
            on delete cascade,
    assigned_by     varchar(255),
    created_at      timestamp with time zone not null,
    updated_at      timestamp with time zone not null
);

alter table user_role
    owner to oms_core_dbo_role;

create index idx_user_role_role
    on user_role (role_id);

create unique index idx_user_role_unique
    on user_role (user_account_id, role_id);

create index idx_user_role_user
    on user_role (user_account_id);

grant delete, insert, select, update on user_role to oms_core_app_role;

grant select on user_role to oms_core_ro_role;

grant delete, insert, select, update on user_role to oms_core_rw_role;

grant delete, insert, select, update on user_role to oms_system_acct;

