IF DB_ID(N'EPORT_HTIT') IS NULL
BEGIN
    CREATE DATABASE EPORT_HTIT;
END
GO

USE EPORT_HTIT;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =========================================================
   1. ORGANIZATION / ACCOUNT / ROLE
   ========================================================= */

CREATE TABLE dbo.ORGANIZATION
(
    org_id           BIGINT IDENTITY(1,1) NOT NULL,
    org_type         NVARCHAR(30) NOT NULL,
    org_code         NVARCHAR(50) NOT NULL,
    org_name         NVARCHAR(255) NOT NULL,
    tax_code         NVARCHAR(50) NULL,
    address          NVARCHAR(500) NULL,
    phone            NVARCHAR(20) NULL,
    email            NVARCHAR(100) NULL,
    status           NVARCHAR(20) NOT NULL CONSTRAINT DF_ORGANIZATION_status DEFAULT (N'ACTIVE'),
    created_at       DATETIME2(0) NOT NULL CONSTRAINT DF_ORGANIZATION_created_at DEFAULT (SYSDATETIME()),
    updated_at       DATETIME2(0) NULL,
    CONSTRAINT PK_ORGANIZATION PRIMARY KEY CLUSTERED (org_id),
    CONSTRAINT CK_ORGANIZATION_org_type CHECK (org_type IN (N'INTERNAL', N'LOGISTICS', N'CARRIER', N'CUSTOMER')),
    CONSTRAINT CK_ORGANIZATION_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_ORGANIZATION_org_code ON dbo.ORGANIZATION(org_code);
GO

CREATE TABLE dbo.LOGISTICS_PROFILE
(
    org_id                    BIGINT NOT NULL,
    logistics_type            NVARCHAR(30) NULL,
    business_license_no       NVARCHAR(100) NULL,
    representative_name       NVARCHAR(255) NULL,
    representative_title      NVARCHAR(100) NULL,
    note                      NVARCHAR(500) NULL,
    CONSTRAINT PK_LOGISTICS_PROFILE PRIMARY KEY CLUSTERED (org_id),
    CONSTRAINT FK_LOGISTICS_PROFILE_ORGANIZATION
        FOREIGN KEY (org_id) REFERENCES dbo.ORGANIZATION(org_id)
);
GO

CREATE TABLE dbo.CARRIER_PROFILE
(
    org_id              BIGINT NOT NULL,
    carrier_code        NVARCHAR(50) NOT NULL,
    operator_code       NVARCHAR(50) NULL,
    note                NVARCHAR(500) NULL,
    CONSTRAINT PK_CARRIER_PROFILE PRIMARY KEY CLUSTERED (org_id),
    CONSTRAINT FK_CARRIER_PROFILE_ORGANIZATION
        FOREIGN KEY (org_id) REFERENCES dbo.ORGANIZATION(org_id)
);
GO

CREATE UNIQUE INDEX UX_CARRIER_PROFILE_carrier_code ON dbo.CARRIER_PROFILE(carrier_code);
GO

CREATE TABLE dbo.DEPARTMENT
(
    dept_id             BIGINT IDENTITY(1,1) NOT NULL,
    org_id              BIGINT NOT NULL,
    parent_dept_id      BIGINT NULL,
    dept_name           NVARCHAR(255) NOT NULL,
    status              NVARCHAR(20) NOT NULL CONSTRAINT DF_DEPARTMENT_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_DEPARTMENT PRIMARY KEY CLUSTERED (dept_id),
    CONSTRAINT FK_DEPARTMENT_ORGANIZATION
        FOREIGN KEY (org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_DEPARTMENT_PARENT
        FOREIGN KEY (parent_dept_id) REFERENCES dbo.DEPARTMENT(dept_id),
    CONSTRAINT CK_DEPARTMENT_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE INDEX IX_DEPARTMENT_org_id ON dbo.DEPARTMENT(org_id);
GO

CREATE TABLE dbo.USER_ACCOUNT
(
    user_id             BIGINT IDENTITY(1,1) NOT NULL,
    org_id              BIGINT NOT NULL,
    dept_id             BIGINT NULL,
    account_type        NVARCHAR(30) NOT NULL,
    username            NVARCHAR(100) NOT NULL,
    password_hash       NVARCHAR(255) NOT NULL,
    full_name           NVARCHAR(255) NOT NULL,
    phone               NVARCHAR(20) NULL,
    email               NVARCHAR(100) NULL,
    gender              NVARCHAR(10) NULL,
    status              NVARCHAR(20) NOT NULL CONSTRAINT DF_USER_ACCOUNT_status DEFAULT (N'NORMAL'),
    created_at          DATETIME2(0) NOT NULL CONSTRAINT DF_USER_ACCOUNT_created_at DEFAULT (SYSDATETIME()),
    updated_at          DATETIME2(0) NULL,
    CONSTRAINT PK_USER_ACCOUNT PRIMARY KEY CLUSTERED (user_id),
    CONSTRAINT FK_USER_ACCOUNT_ORGANIZATION
        FOREIGN KEY (org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_USER_ACCOUNT_DEPARTMENT
        FOREIGN KEY (dept_id) REFERENCES dbo.DEPARTMENT(dept_id),
    CONSTRAINT CK_USER_ACCOUNT_account_type CHECK (account_type IN (N'INTERNAL', N'LOGISTICS', N'CARRIER', N'DRIVER')),
    CONSTRAINT CK_USER_ACCOUNT_status CHECK (status IN (N'NORMAL', N'DISABLE')),
    CONSTRAINT CK_USER_ACCOUNT_gender CHECK (gender IS NULL OR gender IN (N'MALE', N'FEMALE', N'OTHER'))
);
GO

CREATE UNIQUE INDEX UX_USER_ACCOUNT_username ON dbo.USER_ACCOUNT(username);
CREATE INDEX IX_USER_ACCOUNT_org_id ON dbo.USER_ACCOUNT(org_id);
CREATE INDEX IX_USER_ACCOUNT_dept_id ON dbo.USER_ACCOUNT(dept_id);
GO

CREATE TABLE dbo.ROLE
(
    role_id             BIGINT IDENTITY(1,1) NOT NULL,
    role_code           NVARCHAR(50) NOT NULL,
    role_name           NVARCHAR(255) NOT NULL,
    app_code            NVARCHAR(50) NULL,
    sort_order          INT NULL,
    status              NVARCHAR(20) NOT NULL CONSTRAINT DF_ROLE_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_ROLE PRIMARY KEY CLUSTERED (role_id),
    CONSTRAINT CK_ROLE_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_ROLE_role_code ON dbo.ROLE(role_code);
GO

CREATE TABLE dbo.PERMISSION
(
    permission_id       BIGINT IDENTITY(1,1) NOT NULL,
    permission_code     NVARCHAR(50) NOT NULL,
    permission_name     NVARCHAR(255) NOT NULL,
    module_code         NVARCHAR(50) NULL,
    CONSTRAINT PK_PERMISSION PRIMARY KEY CLUSTERED (permission_id)
);
GO

CREATE UNIQUE INDEX UX_PERMISSION_permission_code ON dbo.PERMISSION(permission_code);
GO

CREATE TABLE dbo.USER_ROLE
(
    user_role_id        BIGINT IDENTITY(1,1) NOT NULL,
    user_id             BIGINT NOT NULL,
    role_id             BIGINT NOT NULL,
    assigned_at         DATETIME2(0) NOT NULL CONSTRAINT DF_USER_ROLE_assigned_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_USER_ROLE PRIMARY KEY CLUSTERED (user_role_id),
    CONSTRAINT FK_USER_ROLE_USER_ACCOUNT
        FOREIGN KEY (user_id) REFERENCES dbo.USER_ACCOUNT(user_id),
    CONSTRAINT FK_USER_ROLE_ROLE
        FOREIGN KEY (role_id) REFERENCES dbo.ROLE(role_id)
);
GO

CREATE UNIQUE INDEX UX_USER_ROLE_user_role ON dbo.USER_ROLE(user_id, role_id);
CREATE INDEX IX_USER_ROLE_role_id ON dbo.USER_ROLE(role_id);
GO

CREATE TABLE dbo.ROLE_PERMISSION
(
    role_permission_id  BIGINT IDENTITY(1,1) NOT NULL,
    role_id             BIGINT NOT NULL,
    permission_id       BIGINT NOT NULL,
    is_allowed          BIT NOT NULL CONSTRAINT DF_ROLE_PERMISSION_is_allowed DEFAULT ((1)),
    CONSTRAINT PK_ROLE_PERMISSION PRIMARY KEY CLUSTERED (role_permission_id),
    CONSTRAINT FK_ROLE_PERMISSION_ROLE
        FOREIGN KEY (role_id) REFERENCES dbo.ROLE(role_id),
    CONSTRAINT FK_ROLE_PERMISSION_PERMISSION
        FOREIGN KEY (permission_id) REFERENCES dbo.PERMISSION(permission_id)
);
GO

CREATE UNIQUE INDEX UX_ROLE_PERMISSION_role_permission ON dbo.ROLE_PERMISSION(role_id, permission_id);
CREATE INDEX IX_ROLE_PERMISSION_permission_id ON dbo.ROLE_PERMISSION(permission_id);
GO

/* =========================================================
   2. DRIVER / VEHICLE
   ========================================================= */

CREATE TABLE dbo.DRIVER_PROFILE
(
    driver_id           BIGINT NOT NULL,
    cccd_no             NVARCHAR(20) NULL,
    driver_type         NVARCHAR(30) NULL,
    app_status          NVARCHAR(20) NOT NULL CONSTRAINT DF_DRIVER_PROFILE_app_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_DRIVER_PROFILE PRIMARY KEY CLUSTERED (driver_id),
    CONSTRAINT FK_DRIVER_PROFILE_USER_ACCOUNT
        FOREIGN KEY (driver_id) REFERENCES dbo.USER_ACCOUNT(user_id),
    CONSTRAINT CK_DRIVER_PROFILE_app_status CHECK (app_status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE TABLE dbo.DRIVER_ORG_LINK
(
    link_id             BIGINT IDENTITY(1,1) NOT NULL,
    driver_id           BIGINT NOT NULL,
    logistics_org_id    BIGINT NOT NULL,
    relation_type       NVARCHAR(30) NULL,
    status              NVARCHAR(20) NOT NULL CONSTRAINT DF_DRIVER_ORG_LINK_status DEFAULT (N'ACTIVE'),
    linked_at           DATETIME2(0) NOT NULL CONSTRAINT DF_DRIVER_ORG_LINK_linked_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DRIVER_ORG_LINK PRIMARY KEY CLUSTERED (link_id),
    CONSTRAINT FK_DRIVER_ORG_LINK_DRIVER
        FOREIGN KEY (driver_id) REFERENCES dbo.DRIVER_PROFILE(driver_id),
    CONSTRAINT FK_DRIVER_ORG_LINK_LOGISTICS_ORG
        FOREIGN KEY (logistics_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT CK_DRIVER_ORG_LINK_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_DRIVER_ORG_LINK_driver_org ON dbo.DRIVER_ORG_LINK(driver_id, logistics_org_id);
CREATE INDEX IX_DRIVER_ORG_LINK_logistics_org_id ON dbo.DRIVER_ORG_LINK(logistics_org_id);
GO

CREATE TABLE dbo.VEHICLE
(
    vehicle_id              BIGINT IDENTITY(1,1) NOT NULL,
    logistics_org_id        BIGINT NOT NULL,
    vehicle_type            NVARCHAR(20) NOT NULL,
    plate_no                NVARCHAR(20) NOT NULL,
    size_type               NVARCHAR(20) NULL,
    tare_weight             DECIMAL(18,2) NULL,
    payload_weight          DECIMAL(18,2) NULL,
    inspection_expired_at   DATE NULL,
    status                  NVARCHAR(20) NOT NULL CONSTRAINT DF_VEHICLE_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_VEHICLE PRIMARY KEY CLUSTERED (vehicle_id),
    CONSTRAINT FK_VEHICLE_LOGISTICS_ORG
        FOREIGN KEY (logistics_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT CK_VEHICLE_vehicle_type CHECK (vehicle_type IN (N'TRACTOR', N'TRAILER')),
    CONSTRAINT CK_VEHICLE_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_VEHICLE_plate_no ON dbo.VEHICLE(plate_no);
CREATE INDEX IX_VEHICLE_logistics_org_id ON dbo.VEHICLE(logistics_org_id);
GO

CREATE TABLE dbo.DRIVER_VEHICLE_ASSIGNMENT
(
    assignment_id        BIGINT IDENTITY(1,1) NOT NULL,
    driver_id            BIGINT NOT NULL,
    vehicle_id           BIGINT NOT NULL,
    assigned_at          DATETIME2(0) NOT NULL CONSTRAINT DF_DRIVER_VEHICLE_ASSIGNMENT_assigned_at DEFAULT (SYSDATETIME()),
    unassigned_at        DATETIME2(0) NULL,
    status               NVARCHAR(20) NOT NULL CONSTRAINT DF_DRIVER_VEHICLE_ASSIGNMENT_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_DRIVER_VEHICLE_ASSIGNMENT PRIMARY KEY CLUSTERED (assignment_id),
    CONSTRAINT FK_DRIVER_VEHICLE_ASSIGNMENT_DRIVER
        FOREIGN KEY (driver_id) REFERENCES dbo.DRIVER_PROFILE(driver_id),
    CONSTRAINT FK_DRIVER_VEHICLE_ASSIGNMENT_VEHICLE
        FOREIGN KEY (vehicle_id) REFERENCES dbo.VEHICLE(vehicle_id),
    CONSTRAINT CK_DRIVER_VEHICLE_ASSIGNMENT_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE INDEX IX_DRIVER_VEHICLE_ASSIGNMENT_driver_id ON dbo.DRIVER_VEHICLE_ASSIGNMENT(driver_id);
CREATE INDEX IX_DRIVER_VEHICLE_ASSIGNMENT_vehicle_id ON dbo.DRIVER_VEHICLE_ASSIGNMENT(vehicle_id);
GO

/* =========================================================
   3. VESSEL / VOYAGE / CONTAINER / LOT
   ========================================================= */

CREATE TABLE dbo.VESSEL
(
    vessel_id            BIGINT IDENTITY(1,1) NOT NULL,
    carrier_org_id       BIGINT NOT NULL,
    vessel_code          NVARCHAR(50) NOT NULL,
    vessel_name          NVARCHAR(255) NOT NULL,
    status               NVARCHAR(20) NOT NULL CONSTRAINT DF_VESSEL_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_VESSEL PRIMARY KEY CLUSTERED (vessel_id),
    CONSTRAINT FK_VESSEL_CARRIER_ORG
        FOREIGN KEY (carrier_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT CK_VESSEL_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_VESSEL_vessel_code ON dbo.VESSEL(vessel_code);
CREATE INDEX IX_VESSEL_carrier_org_id ON dbo.VESSEL(carrier_org_id);
GO

CREATE TABLE dbo.VOYAGE
(
    voyage_id            BIGINT IDENTITY(1,1) NOT NULL,
    vessel_id            BIGINT NOT NULL,
    voyage_no            NVARCHAR(50) NOT NULL,
    eta                  DATETIME2(0) NULL,
    etb                  DATETIME2(0) NULL,
    etd                  DATETIME2(0) NULL,
    ata                  DATETIME2(0) NULL,
    atd                  DATETIME2(0) NULL,
    status               NVARCHAR(20) NOT NULL CONSTRAINT DF_VOYAGE_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_VOYAGE PRIMARY KEY CLUSTERED (voyage_id),
    CONSTRAINT FK_VOYAGE_VESSEL
        FOREIGN KEY (vessel_id) REFERENCES dbo.VESSEL(vessel_id),
    CONSTRAINT CK_VOYAGE_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_VOYAGE_vessel_voyage_no ON dbo.VOYAGE(vessel_id, voyage_no);
GO

CREATE TABLE dbo.CONTAINER
(
    container_id         BIGINT IDENTITY(1,1) NOT NULL,
    container_no         NVARCHAR(20) NOT NULL,
    size_type            NVARCHAR(10) NULL,
    fe_flag              NVARCHAR(5) NULL,
    iso_code             NVARCHAR(10) NULL,
    current_status       NVARCHAR(30) NULL,
    CONSTRAINT PK_CONTAINER PRIMARY KEY CLUSTERED (container_id)
);
GO

CREATE UNIQUE INDEX UX_CONTAINER_container_no ON dbo.CONTAINER(container_no);
GO

CREATE TABLE dbo.LOT
(
    lot_id               BIGINT IDENTITY(1,1) NOT NULL,
    lot_no               NVARCHAR(50) NOT NULL,
    lot_type             NVARCHAR(30) NOT NULL,
    cargo_direction      NVARCHAR(20) NULL,
    customer_org_id      BIGINT NOT NULL,
    voyage_id            BIGINT NULL,
    carrier_org_id       BIGINT NULL,
    bl_no                NVARCHAR(50) NULL,
    booking_no           NVARCHAR(50) NULL,
    do_type              NVARCHAR(20) NULL,
    transport_mode       NVARCHAR(30) NULL,
    contact_name         NVARCHAR(255) NULL,
    contact_phone        NVARCHAR(20) NULL,
    expiry_date          DATE NULL,
    note                 NVARCHAR(1000) NULL,
    status               NVARCHAR(30) NOT NULL CONSTRAINT DF_LOT_status DEFAULT (N'DRAFT'),
    created_by           BIGINT NOT NULL,
    created_at           DATETIME2(0) NOT NULL CONSTRAINT DF_LOT_created_at DEFAULT (SYSDATETIME()),
    updated_at           DATETIME2(0) NULL,
    CONSTRAINT PK_LOT PRIMARY KEY CLUSTERED (lot_id),
    CONSTRAINT FK_LOT_CUSTOMER_ORG
        FOREIGN KEY (customer_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_LOT_VOYAGE
        FOREIGN KEY (voyage_id) REFERENCES dbo.VOYAGE(voyage_id),
    CONSTRAINT FK_LOT_CARRIER_ORG
        FOREIGN KEY (carrier_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_LOT_CREATED_BY
        FOREIGN KEY (created_by) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE UNIQUE INDEX UX_LOT_lot_no ON dbo.LOT(lot_no);
CREATE INDEX IX_LOT_customer_org_id ON dbo.LOT(customer_org_id);
CREATE INDEX IX_LOT_voyage_id ON dbo.LOT(voyage_id);
CREATE INDEX IX_LOT_carrier_org_id ON dbo.LOT(carrier_org_id);
CREATE INDEX IX_LOT_bl_no ON dbo.LOT(bl_no);
CREATE INDEX IX_LOT_booking_no ON dbo.LOT(booking_no);
GO

CREATE TABLE dbo.LOT_ATTACHMENT
(
    attachment_id        BIGINT IDENTITY(1,1) NOT NULL,
    lot_id               BIGINT NOT NULL,
    file_name            NVARCHAR(255) NOT NULL,
    file_url             NVARCHAR(1000) NOT NULL,
    file_type            NVARCHAR(50) NULL,
    uploaded_by          BIGINT NOT NULL,
    uploaded_at          DATETIME2(0) NOT NULL CONSTRAINT DF_LOT_ATTACHMENT_uploaded_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_LOT_ATTACHMENT PRIMARY KEY CLUSTERED (attachment_id),
    CONSTRAINT FK_LOT_ATTACHMENT_LOT
        FOREIGN KEY (lot_id) REFERENCES dbo.LOT(lot_id),
    CONSTRAINT FK_LOT_ATTACHMENT_USER_ACCOUNT
        FOREIGN KEY (uploaded_by) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE INDEX IX_LOT_ATTACHMENT_lot_id ON dbo.LOT_ATTACHMENT(lot_id);
GO

CREATE TABLE dbo.SERVICE_CATALOG
(
    service_id           BIGINT IDENTITY(1,1) NOT NULL,
    service_code         NVARCHAR(50) NOT NULL,
    service_name         NVARCHAR(255) NOT NULL,
    service_group        NVARCHAR(50) NULL,
    default_unit_price   DECIMAL(18,2) NULL,
    default_tax_rate     DECIMAL(5,2) NULL,
    status               NVARCHAR(20) NOT NULL CONSTRAINT DF_SERVICE_CATALOG_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_SERVICE_CATALOG PRIMARY KEY CLUSTERED (service_id),
    CONSTRAINT CK_SERVICE_CATALOG_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_SERVICE_CATALOG_service_code ON dbo.SERVICE_CATALOG(service_code);
GO

CREATE TABLE dbo.LOT_ITEM
(
    lot_item_id           BIGINT IDENTITY(1,1) NOT NULL,
    lot_id                BIGINT NOT NULL,
    container_id          BIGINT NULL,
    container_no_snapshot NVARCHAR(20) NOT NULL,
    size_type             NVARCHAR(10) NULL,
    fe_flag               NVARCHAR(5) NULL,
    cargo_type            NVARCHAR(50) NULL,
    gross_weight          DECIMAL(18,2) NULL,
    seal_no               NVARCHAR(50) NULL,
    temperature           DECIMAL(8,2) NULL,
    ventilation           DECIMAL(8,2) NULL,
    oog_top               DECIMAL(8,2) NULL,
    oog_left              DECIMAL(8,2) NULL,
    oog_right             DECIMAL(8,2) NULL,
    yard_position         NVARCHAR(100) NULL,
    requested_at          DATETIME2(0) NULL,
    completed_at          DATETIME2(0) NULL,
    pipeline_status       NVARCHAR(30) NULL,
    status                NVARCHAR(30) NOT NULL CONSTRAINT DF_LOT_ITEM_status DEFAULT (N'PENDING'),
    CONSTRAINT PK_LOT_ITEM PRIMARY KEY CLUSTERED (lot_item_id),
    CONSTRAINT FK_LOT_ITEM_LOT
        FOREIGN KEY (lot_id) REFERENCES dbo.LOT(lot_id),
    CONSTRAINT FK_LOT_ITEM_CONTAINER
        FOREIGN KEY (container_id) REFERENCES dbo.CONTAINER(container_id)
);
GO

CREATE INDEX IX_LOT_ITEM_lot_id ON dbo.LOT_ITEM(lot_id);
CREATE INDEX IX_LOT_ITEM_container_id ON dbo.LOT_ITEM(container_id);
CREATE INDEX IX_LOT_ITEM_container_no_snapshot ON dbo.LOT_ITEM(container_no_snapshot);
GO

CREATE TABLE dbo.LOT_ITEM_SERVICE
(
    item_service_id      BIGINT IDENTITY(1,1) NOT NULL,
    lot_item_id          BIGINT NOT NULL,
    service_id           BIGINT NOT NULL,
    quantity             INT NOT NULL CONSTRAINT DF_LOT_ITEM_SERVICE_quantity DEFAULT ((1)),
    unit_price           DECIMAL(18,2) NOT NULL,
    tax_rate             DECIMAL(5,2) NOT NULL CONSTRAINT DF_LOT_ITEM_SERVICE_tax_rate DEFAULT ((0)),
    service_status       NVARCHAR(30) NOT NULL CONSTRAINT DF_LOT_ITEM_SERVICE_status DEFAULT (N'PENDING'),
    requested_at         DATETIME2(0) NULL,
    note                 NVARCHAR(1000) NULL,
    CONSTRAINT PK_LOT_ITEM_SERVICE PRIMARY KEY CLUSTERED (item_service_id),
    CONSTRAINT FK_LOT_ITEM_SERVICE_LOT_ITEM
        FOREIGN KEY (lot_item_id) REFERENCES dbo.LOT_ITEM(lot_item_id),
    CONSTRAINT FK_LOT_ITEM_SERVICE_SERVICE_CATALOG
        FOREIGN KEY (service_id) REFERENCES dbo.SERVICE_CATALOG(service_id)
);
GO

CREATE INDEX IX_LOT_ITEM_SERVICE_lot_item_id ON dbo.LOT_ITEM_SERVICE(lot_item_id);
CREATE INDEX IX_LOT_ITEM_SERVICE_service_id ON dbo.LOT_ITEM_SERVICE(service_id);
GO

/* =========================================================
   4. APPROVAL
   ========================================================= */

CREATE TABLE dbo.APPROVAL
(
    approval_id          BIGINT IDENTITY(1,1) NOT NULL,
    lot_id               BIGINT NOT NULL,
    reviewer_id          BIGINT NOT NULL,
    approval_type        NVARCHAR(30) NOT NULL,
    approval_status      NVARCHAR(30) NOT NULL,
    note                 NVARCHAR(1000) NULL,
    catos_note           NVARCHAR(1000) NULL,
    approved_at          DATETIME2(0) NULL,
    cancelled_at         DATETIME2(0) NULL,
    CONSTRAINT PK_APPROVAL PRIMARY KEY CLUSTERED (approval_id),
    CONSTRAINT FK_APPROVAL_LOT
        FOREIGN KEY (lot_id) REFERENCES dbo.LOT(lot_id),
    CONSTRAINT FK_APPROVAL_REVIEWER
        FOREIGN KEY (reviewer_id) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE INDEX IX_APPROVAL_lot_id ON dbo.APPROVAL(lot_id);
CREATE INDEX IX_APPROVAL_reviewer_id ON dbo.APPROVAL(reviewer_id);
GO

/* =========================================================
   5. PAYMENT / INVOICE / RECONCILIATION
   ========================================================= */

CREATE TABLE dbo.PAYMENT_ORDER
(
    payment_id            BIGINT IDENTITY(1,1) NOT NULL,
    lot_id                BIGINT NOT NULL,
    payment_order_no      NVARCHAR(50) NOT NULL,
    payment_method        NVARCHAR(30) NOT NULL,
    invoice_option        NVARCHAR(30) NULL,
    subtotal_amount       DECIMAL(18,2) NOT NULL CONSTRAINT DF_PAYMENT_ORDER_subtotal DEFAULT ((0)),
    tax_amount            DECIMAL(18,2) NOT NULL CONSTRAINT DF_PAYMENT_ORDER_tax DEFAULT ((0)),
    total_amount          DECIMAL(18,2) NOT NULL CONSTRAINT DF_PAYMENT_ORDER_total DEFAULT ((0)),
    bank_virtual_account  NVARCHAR(50) NULL,
    qr_expired_at         DATETIME2(0) NULL,
    payment_status        NVARCHAR(30) NOT NULL CONSTRAINT DF_PAYMENT_ORDER_status DEFAULT (N'PENDING'),
    created_at            DATETIME2(0) NOT NULL CONSTRAINT DF_PAYMENT_ORDER_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_PAYMENT_ORDER PRIMARY KEY CLUSTERED (payment_id),
    CONSTRAINT FK_PAYMENT_ORDER_LOT
        FOREIGN KEY (lot_id) REFERENCES dbo.LOT(lot_id)
);
GO

CREATE UNIQUE INDEX UX_PAYMENT_ORDER_payment_order_no ON dbo.PAYMENT_ORDER(payment_order_no);
CREATE INDEX IX_PAYMENT_ORDER_lot_id ON dbo.PAYMENT_ORDER(lot_id);
GO

CREATE TABLE dbo.PAYMENT_LINE
(
    payment_line_id       BIGINT IDENTITY(1,1) NOT NULL,
    payment_id            BIGINT NOT NULL,
    item_service_id       BIGINT NULL,
    line_description      NVARCHAR(255) NOT NULL,
    quantity              INT NOT NULL CONSTRAINT DF_PAYMENT_LINE_quantity DEFAULT ((1)),
    unit_price            DECIMAL(18,2) NOT NULL,
    tax_rate              DECIMAL(5,2) NOT NULL CONSTRAINT DF_PAYMENT_LINE_tax DEFAULT ((0)),
    line_amount           DECIMAL(18,2) NOT NULL,
    CONSTRAINT PK_PAYMENT_LINE PRIMARY KEY CLUSTERED (payment_line_id),
    CONSTRAINT FK_PAYMENT_LINE_PAYMENT_ORDER
        FOREIGN KEY (payment_id) REFERENCES dbo.PAYMENT_ORDER(payment_id),
    CONSTRAINT FK_PAYMENT_LINE_LOT_ITEM_SERVICE
        FOREIGN KEY (item_service_id) REFERENCES dbo.LOT_ITEM_SERVICE(item_service_id)
);
GO

CREATE INDEX IX_PAYMENT_LINE_payment_id ON dbo.PAYMENT_LINE(payment_id);
CREATE INDEX IX_PAYMENT_LINE_item_service_id ON dbo.PAYMENT_LINE(item_service_id);
GO

CREATE TABLE dbo.PAYMENT_TRANSACTION
(
    transaction_id        BIGINT IDENTITY(1,1) NOT NULL,
    payment_id            BIGINT NOT NULL,
    gateway_name          NVARCHAR(50) NOT NULL,
    bank_transaction_id   NVARCHAR(100) NULL,
    accounting_ref        NVARCHAR(100) NULL,
    debit_account_no      NVARCHAR(50) NULL,
    transaction_time      DATETIME2(0) NULL,
    paid_amount           DECIMAL(18,2) NOT NULL CONSTRAINT DF_PAYMENT_TRANSACTION_paid_amount DEFAULT ((0)),
    transaction_status    NVARCHAR(30) NOT NULL CONSTRAINT DF_PAYMENT_TRANSACTION_status DEFAULT (N'PENDING'),
    callback_payload      NVARCHAR(MAX) NULL,
    CONSTRAINT PK_PAYMENT_TRANSACTION PRIMARY KEY CLUSTERED (transaction_id),
    CONSTRAINT FK_PAYMENT_TRANSACTION_PAYMENT_ORDER
        FOREIGN KEY (payment_id) REFERENCES dbo.PAYMENT_ORDER(payment_id)
);
GO

CREATE INDEX IX_PAYMENT_TRANSACTION_payment_id ON dbo.PAYMENT_TRANSACTION(payment_id);
CREATE INDEX IX_PAYMENT_TRANSACTION_bank_transaction_id ON dbo.PAYMENT_TRANSACTION(bank_transaction_id);
GO

CREATE TABLE dbo.INVOICE
(
    invoice_id            BIGINT IDENTITY(1,1) NOT NULL,
    payment_id            BIGINT NOT NULL,
    invoice_no            NVARCHAR(50) NULL,
    tax_code              NVARCHAR(50) NULL,
    company_name          NVARCHAR(255) NULL,
    company_address       NVARCHAR(500) NULL,
    issued_at             DATETIME2(0) NULL,
    provider_name         NVARCHAR(100) NULL,
    pdf_url               NVARCHAR(1000) NULL,
    invoice_status        NVARCHAR(30) NOT NULL CONSTRAINT DF_INVOICE_status DEFAULT (N'DRAFT'),
    CONSTRAINT PK_INVOICE PRIMARY KEY CLUSTERED (invoice_id),
    CONSTRAINT FK_INVOICE_PAYMENT_ORDER
        FOREIGN KEY (payment_id) REFERENCES dbo.PAYMENT_ORDER(payment_id)
);
GO

CREATE UNIQUE INDEX UX_INVOICE_payment_id ON dbo.INVOICE(payment_id);
CREATE UNIQUE INDEX UX_INVOICE_invoice_no
    ON dbo.INVOICE(invoice_no)
    WHERE invoice_no IS NOT NULL;
GO

CREATE TABLE dbo.RECONCILIATION
(
    reconciliation_id      BIGINT IDENTITY(1,1) NOT NULL,
    transaction_id         BIGINT NOT NULL,
    reconciliation_date    DATE NOT NULL,
    reconciliation_status  NVARCHAR(30) NOT NULL,
    note                   NVARCHAR(1000) NULL,
    CONSTRAINT PK_RECONCILIATION PRIMARY KEY CLUSTERED (reconciliation_id),
    CONSTRAINT FK_RECONCILIATION_PAYMENT_TRANSACTION
        FOREIGN KEY (transaction_id) REFERENCES dbo.PAYMENT_TRANSACTION(transaction_id)
);
GO

CREATE UNIQUE INDEX UX_RECONCILIATION_transaction_id ON dbo.RECONCILIATION(transaction_id);
GO

/* =========================================================
   6. EDO / CUSTOMS
   ========================================================= */

CREATE TABLE dbo.EDO_HEADER
(
    edo_id                BIGINT IDENTITY(1,1) NOT NULL,
    carrier_org_id        BIGINT NOT NULL,
    voyage_id             BIGINT NULL,
    bl_no                 NVARCHAR(50) NOT NULL,
    edo_no                NVARCHAR(50) NOT NULL,
    consignee_org_id      BIGINT NULL,
    tax_code              NVARCHAR(50) NULL,
    valid_until           DATE NULL,
    release_depot         NVARCHAR(255) NULL,
    status                NVARCHAR(30) NOT NULL CONSTRAINT DF_EDO_HEADER_status DEFAULT (N'ACTIVE'),
    issued_by             BIGINT NOT NULL,
    issued_at             DATETIME2(0) NOT NULL CONSTRAINT DF_EDO_HEADER_issued_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_EDO_HEADER PRIMARY KEY CLUSTERED (edo_id),
    CONSTRAINT FK_EDO_HEADER_CARRIER_ORG
        FOREIGN KEY (carrier_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_EDO_HEADER_VOYAGE
        FOREIGN KEY (voyage_id) REFERENCES dbo.VOYAGE(voyage_id),
    CONSTRAINT FK_EDO_HEADER_CONSIGNEE_ORG
        FOREIGN KEY (consignee_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_EDO_HEADER_ISSUED_BY
        FOREIGN KEY (issued_by) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE UNIQUE INDEX UX_EDO_HEADER_edo_no ON dbo.EDO_HEADER(edo_no);
CREATE INDEX IX_EDO_HEADER_bl_no ON dbo.EDO_HEADER(bl_no);
GO

CREATE TABLE dbo.EDO_ITEM
(
    edo_item_id            BIGINT IDENTITY(1,1) NOT NULL,
    edo_id                 BIGINT NOT NULL,
    container_id           BIGINT NULL,
    container_no_snapshot  NVARCHAR(20) NOT NULL,
    size_type              NVARCHAR(10) NULL,
    gross_weight           DECIMAL(18,2) NULL,
    free_day_until         DATE NULL,
    return_depot           NVARCHAR(255) NULL,
    lock_status            NVARCHAR(20) NOT NULL CONSTRAINT DF_EDO_ITEM_lock_status DEFAULT (N'UNLOCKED'),
    item_status            NVARCHAR(30) NOT NULL CONSTRAINT DF_EDO_ITEM_item_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_EDO_ITEM PRIMARY KEY CLUSTERED (edo_item_id),
    CONSTRAINT FK_EDO_ITEM_EDO_HEADER
        FOREIGN KEY (edo_id) REFERENCES dbo.EDO_HEADER(edo_id),
    CONSTRAINT FK_EDO_ITEM_CONTAINER
        FOREIGN KEY (container_id) REFERENCES dbo.CONTAINER(container_id),
    CONSTRAINT CK_EDO_ITEM_lock_status CHECK (lock_status IN (N'LOCKED', N'UNLOCKED'))
);
GO

CREATE INDEX IX_EDO_ITEM_edo_id ON dbo.EDO_ITEM(edo_id);
CREATE INDEX IX_EDO_ITEM_container_id ON dbo.EDO_ITEM(container_id);
GO

CREATE TABLE dbo.CUSTOMS_LOCATION
(
    customs_location_id     BIGINT IDENTITY(1,1) NOT NULL,
    customs_location_code   NVARCHAR(50) NOT NULL,
    customs_location_name   NVARCHAR(255) NOT NULL,
    address                 NVARCHAR(500) NULL,
    status                  NVARCHAR(20) NOT NULL CONSTRAINT DF_CUSTOMS_LOCATION_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_CUSTOMS_LOCATION PRIMARY KEY CLUSTERED (customs_location_id),
    CONSTRAINT CK_CUSTOMS_LOCATION_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE UNIQUE INDEX UX_CUSTOMS_LOCATION_code ON dbo.CUSTOMS_LOCATION(customs_location_code);
GO

CREATE TABLE dbo.CUSTOMS_CLEARANCE
(
    clearance_id            BIGINT IDENTITY(1,1) NOT NULL,
    lot_item_id             BIGINT NOT NULL,
    customs_location_id     BIGINT NULL,
    declaration_no          NVARCHAR(50) NULL,
    accis_declaration_no    NVARCHAR(50) NULL,
    tax_code                NVARCHAR(50) NULL,
    clearance_status        NVARCHAR(30) NOT NULL,
    clearance_checked_at    DATETIME2(0) NULL,
    response_payload        NVARCHAR(MAX) NULL,
    CONSTRAINT PK_CUSTOMS_CLEARANCE PRIMARY KEY CLUSTERED (clearance_id),
    CONSTRAINT FK_CUSTOMS_CLEARANCE_LOT_ITEM
        FOREIGN KEY (lot_item_id) REFERENCES dbo.LOT_ITEM(lot_item_id),
    CONSTRAINT FK_CUSTOMS_CLEARANCE_CUSTOMS_LOCATION
        FOREIGN KEY (customs_location_id) REFERENCES dbo.CUSTOMS_LOCATION(customs_location_id)
);
GO

CREATE INDEX IX_CUSTOMS_CLEARANCE_lot_item_id ON dbo.CUSTOMS_CLEARANCE(lot_item_id);
CREATE INDEX IX_CUSTOMS_CLEARANCE_declaration_no ON dbo.CUSTOMS_CLEARANCE(declaration_no);
GO

/* =========================================================
   7. DISPATCH / DRIVER RECEIVE
   ========================================================= */

CREATE TABLE dbo.DISPATCH_ASSIGNMENT
(
    dispatch_id            BIGINT IDENTITY(1,1) NOT NULL,
    lot_item_id            BIGINT NOT NULL,
    dispatch_mode          NVARCHAR(30) NULL,
    assigned_driver_id     BIGINT NULL,
    delegated_org_id       BIGINT NULL,
    assigned_by            BIGINT NOT NULL,
    assigned_at            DATETIME2(0) NOT NULL CONSTRAINT DF_DISPATCH_ASSIGNMENT_assigned_at DEFAULT (SYSDATETIME()),
    dispatch_status        NVARCHAR(30) NOT NULL CONSTRAINT DF_DISPATCH_ASSIGNMENT_status DEFAULT (N'PENDING'),
    note                   NVARCHAR(1000) NULL,
    CONSTRAINT PK_DISPATCH_ASSIGNMENT PRIMARY KEY CLUSTERED (dispatch_id),
    CONSTRAINT FK_DISPATCH_ASSIGNMENT_LOT_ITEM
        FOREIGN KEY (lot_item_id) REFERENCES dbo.LOT_ITEM(lot_item_id),
    CONSTRAINT FK_DISPATCH_ASSIGNMENT_DRIVER
        FOREIGN KEY (assigned_driver_id) REFERENCES dbo.DRIVER_PROFILE(driver_id),
    CONSTRAINT FK_DISPATCH_ASSIGNMENT_DELEGATED_ORG
        FOREIGN KEY (delegated_org_id) REFERENCES dbo.ORGANIZATION(org_id),
    CONSTRAINT FK_DISPATCH_ASSIGNMENT_ASSIGNED_BY
        FOREIGN KEY (assigned_by) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE INDEX IX_DISPATCH_ASSIGNMENT_lot_item_id ON dbo.DISPATCH_ASSIGNMENT(lot_item_id);
CREATE INDEX IX_DISPATCH_ASSIGNMENT_assigned_driver_id ON dbo.DISPATCH_ASSIGNMENT(assigned_driver_id);
GO

CREATE TABLE dbo.DRIVER_JOB_RECEIVE
(
    receive_id              BIGINT IDENTITY(1,1) NOT NULL,
    dispatch_id             BIGINT NOT NULL,
    driver_id               BIGINT NOT NULL,
    tractor_vehicle_id      BIGINT NULL,
    trailer_vehicle_id      BIGINT NULL,
    received_at             DATETIME2(0) NULL,
    qr_token                NVARCHAR(255) NULL,
    receive_status          NVARCHAR(30) NOT NULL CONSTRAINT DF_DRIVER_JOB_RECEIVE_status DEFAULT (N'PENDING'),
    catos_remark            NVARCHAR(1000) NULL,
    CONSTRAINT PK_DRIVER_JOB_RECEIVE PRIMARY KEY CLUSTERED (receive_id),
    CONSTRAINT FK_DRIVER_JOB_RECEIVE_DISPATCH_ASSIGNMENT
        FOREIGN KEY (dispatch_id) REFERENCES dbo.DISPATCH_ASSIGNMENT(dispatch_id),
    CONSTRAINT FK_DRIVER_JOB_RECEIVE_DRIVER
        FOREIGN KEY (driver_id) REFERENCES dbo.DRIVER_PROFILE(driver_id),
    CONSTRAINT FK_DRIVER_JOB_RECEIVE_TRACTOR
        FOREIGN KEY (tractor_vehicle_id) REFERENCES dbo.VEHICLE(vehicle_id),
    CONSTRAINT FK_DRIVER_JOB_RECEIVE_TRAILER
        FOREIGN KEY (trailer_vehicle_id) REFERENCES dbo.VEHICLE(vehicle_id)
);
GO

CREATE INDEX IX_DRIVER_JOB_RECEIVE_dispatch_id ON dbo.DRIVER_JOB_RECEIVE(dispatch_id);
CREATE INDEX IX_DRIVER_JOB_RECEIVE_driver_id ON dbo.DRIVER_JOB_RECEIVE(driver_id);
GO

CREATE TABLE dbo.DRIVER_SEAL_EVIDENCE
(
    evidence_id             BIGINT IDENTITY(1,1) NOT NULL,
    receive_id              BIGINT NOT NULL,
    seal_no                 NVARCHAR(50) NULL,
    image_url               NVARCHAR(1000) NOT NULL,
    captured_at             DATETIME2(0) NOT NULL CONSTRAINT DF_DRIVER_SEAL_EVIDENCE_captured_at DEFAULT (SYSDATETIME()),
    status                  NVARCHAR(20) NOT NULL CONSTRAINT DF_DRIVER_SEAL_EVIDENCE_status DEFAULT (N'ACTIVE'),
    CONSTRAINT PK_DRIVER_SEAL_EVIDENCE PRIMARY KEY CLUSTERED (evidence_id),
    CONSTRAINT FK_DRIVER_SEAL_EVIDENCE_DRIVER_JOB_RECEIVE
        FOREIGN KEY (receive_id) REFERENCES dbo.DRIVER_JOB_RECEIVE(receive_id),
    CONSTRAINT CK_DRIVER_SEAL_EVIDENCE_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
);
GO

CREATE INDEX IX_DRIVER_SEAL_EVIDENCE_receive_id ON dbo.DRIVER_SEAL_EVIDENCE(receive_id);
GO

/* =========================================================
   8. AUDIT / INTEGRATION LOG
   ========================================================= */

CREATE TABLE dbo.AUDIT_LOG
(
    audit_id               BIGINT IDENTITY(1,1) NOT NULL,
    entity_type            NVARCHAR(50) NOT NULL,
    entity_id              BIGINT NOT NULL,
    action_type            NVARCHAR(30) NOT NULL,
    old_value              NVARCHAR(MAX) NULL,
    new_value              NVARCHAR(MAX) NULL,
    performed_by           BIGINT NOT NULL,
    performed_at           DATETIME2(0) NOT NULL CONSTRAINT DF_AUDIT_LOG_performed_at DEFAULT (SYSDATETIME()),
    reason                 NVARCHAR(1000) NULL,
    CONSTRAINT PK_AUDIT_LOG PRIMARY KEY CLUSTERED (audit_id),
    CONSTRAINT FK_AUDIT_LOG_USER_ACCOUNT
        FOREIGN KEY (performed_by) REFERENCES dbo.USER_ACCOUNT(user_id)
);
GO

CREATE INDEX IX_AUDIT_LOG_entity ON dbo.AUDIT_LOG(entity_type, entity_id);
CREATE INDEX IX_AUDIT_LOG_performed_by ON dbo.AUDIT_LOG(performed_by);
GO

CREATE TABLE dbo.INTEGRATION_LOG
(
    integration_log_id     BIGINT IDENTITY(1,1) NOT NULL,
    system_name            NVARCHAR(50) NOT NULL,
    api_name               NVARCHAR(100) NOT NULL,
    reference_no           NVARCHAR(100) NULL,
    request_payload        NVARCHAR(MAX) NULL,
    response_payload       NVARCHAR(MAX) NULL,
    http_status            INT NULL,
    business_status        NVARCHAR(30) NULL,
    created_at             DATETIME2(0) NOT NULL CONSTRAINT DF_INTEGRATION_LOG_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_INTEGRATION_LOG PRIMARY KEY CLUSTERED (integration_log_id)
);
GO

CREATE INDEX IX_INTEGRATION_LOG_system_name ON dbo.INTEGRATION_LOG(system_name);
CREATE INDEX IX_INTEGRATION_LOG_reference_no ON dbo.INTEGRATION_LOG(reference_no);
GO