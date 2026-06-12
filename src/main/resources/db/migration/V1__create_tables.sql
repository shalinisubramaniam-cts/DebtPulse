CREATE TABLE users (
    user_id VARCHAR(36) PRIMARY KEY, full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL, branch_id VARCHAR(20) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE', created_at DATETIME(6)
);
CREATE TABLE delinquent_account (
    account_id VARCHAR(36) PRIMARY KEY, loan_ref VARCHAR(50) UNIQUE NOT NULL,
    borrower_name VARCHAR(100) NOT NULL, phone VARCHAR(20), address VARCHAR(500),
    principal_amount DECIMAL(15,2) NOT NULL, total_overdue DECIMAL(15,2) NOT NULL,
    dpd INT DEFAULT 0, bucket VARCHAR(20), status VARCHAR(20) DEFAULT 'ACTIVE',
    assigned_agent_id VARCHAR(36), created_at DATETIME(6), updated_at DATETIME(6),
    FOREIGN KEY (assigned_agent_id) REFERENCES users(user_id)
);
CREATE TABLE collateral_asset (
    asset_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    asset_type VARCHAR(50), description VARCHAR(500), estimated_value DECIMAL(15,2),
    verification_status VARCHAR(30) DEFAULT 'UNVERIFIED', last_verified_date DATE,
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id)
);
CREATE TABLE borrower_contact (
    contact_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    contact_type VARCHAR(30), name VARCHAR(100), phone VARCHAR(20),
    relationship VARCHAR(50), status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id)
);
CREATE TABLE contact_attempt (
    attempt_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    agent_id VARCHAR(36) NOT NULL, attempt_date DATE, channel VARCHAR(20),
    outcome VARCHAR(30), notes VARCHAR(1000),
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (agent_id) REFERENCES users(user_id)
);
CREATE TABLE promise_to_pay (
    ptp_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    agent_id VARCHAR(36) NOT NULL, ptp_date DATE, ptp_amount DECIMAL(15,2) NOT NULL,
    commitment_date DATE NOT NULL, actual_paid DECIMAL(15,2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (agent_id) REFERENCES users(user_id)
);
CREATE TABLE field_visit (
    visit_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, scheduled_date DATE, visit_date DATE,
    borrower_met TINYINT(1) DEFAULT 0, asset_sighted TINYINT(1) DEFAULT 0,
    outcome VARCHAR(2000), next_action VARCHAR(500), status VARCHAR(30) DEFAULT 'SCHEDULED',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE asset_verification_report (
    report_id VARCHAR(36) PRIMARY KEY, visit_id VARCHAR(36) NOT NULL,
    asset_id VARCHAR(36) NOT NULL, asset_condition VARCHAR(20), current_location VARCHAR(500),
    realisable_value DECIMAL(15,2), remarks VARCHAR(1000), verified_by VARCHAR(36),
    verification_date DATE,
    FOREIGN KEY (visit_id) REFERENCES field_visit(visit_id),
    FOREIGN KEY (asset_id) REFERENCES collateral_asset(asset_id),
    FOREIGN KEY (verified_by) REFERENCES users(user_id)
);
CREATE TABLE settlement_proposal (
    proposal_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, outstanding_amount DECIMAL(15,2) NOT NULL,
    settlement_amount DECIMAL(15,2) NOT NULL, haircut_percent DECIMAL(6,2),
    payment_deadline DATE NOT NULL, required_level VARCHAR(5), current_step VARCHAR(5),
    status VARCHAR(30) DEFAULT 'PENDING_APPROVAL', notes VARCHAR(1000), created_at DATETIME(6),
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE approval_step (
    step_id VARCHAR(36) PRIMARY KEY, settlement_id VARCHAR(36) NOT NULL,
    level VARCHAR(5) NOT NULL, approver_id VARCHAR(36),
    decision VARCHAR(20) DEFAULT 'PENDING', remarks VARCHAR(1000), decided_at DATETIME(6),
    FOREIGN KEY (settlement_id) REFERENCES settlement_proposal(proposal_id),
    FOREIGN KEY (approver_id) REFERENCES users(user_id)
);
CREATE TABLE restructuring_proposal (
    proposal_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, revised_tenure_months INT,
    revised_emi DECIMAL(12,2), waiver_amount DECIMAL(12,2), start_date DATE,
    status VARCHAR(30) DEFAULT 'DRAFT',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE legal_case (
    case_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, case_type VARCHAR(40), filing_date DATE,
    court_name VARCHAR(200), case_number VARCHAR(100), status VARCHAR(30) DEFAULT 'FILED',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE court_hearing (
    hearing_id VARCHAR(36) PRIMARY KEY, case_id VARCHAR(36) NOT NULL,
    hearing_date DATE, outcome VARCHAR(30), next_hearing_date DATE, notes VARCHAR(1000),
    FOREIGN KEY (case_id) REFERENCES legal_case(case_id)
);
CREATE TABLE recovery_order (
    order_id VARCHAR(36) PRIMARY KEY, case_id VARCHAR(36) NOT NULL,
    order_type VARCHAR(30), issued_date DATE, execution_deadline DATE,
    status VARCHAR(30) DEFAULT 'ISSUED',
    FOREIGN KEY (case_id) REFERENCES legal_case(case_id)
);
CREATE TABLE notification (
    notif_id VARCHAR(36) PRIMARY KEY, user_id VARCHAR(36) NOT NULL,
    message VARCHAR(2000), category VARCHAR(30), status VARCHAR(20) DEFAULT 'UNREAD',
    link VARCHAR(200), created_at DATETIME(6),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE audit_log (
    audit_id VARCHAR(36) PRIMARY KEY, user_id VARCHAR(36), action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(60), record_id VARCHAR(36), old_value VARCHAR(200),
    new_value VARCHAR(200), timestamp DATETIME(6),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
