CREATE TRIGGER trg_classify_bucket_insert
BEFORE INSERT ON delinquent_account FOR EACH ROW
SET NEW.bucket = CASE
    WHEN NEW.dpd BETWEEN 1 AND 30 THEN 'X30'
    WHEN NEW.dpd BETWEEN 31 AND 60 THEN 'X60'
    WHEN NEW.dpd BETWEEN 61 AND 90 THEN 'X90'
    WHEN NEW.dpd BETWEEN 91 AND 120 THEN 'X120'
    WHEN NEW.dpd BETWEEN 121 AND 180 THEN 'X180'
    WHEN NEW.dpd BETWEEN 181 AND 300 THEN 'NPA'
    WHEN NEW.dpd > 300 THEN 'WRITE_OFF'
    ELSE 'X30' END;

CREATE TRIGGER trg_classify_bucket_update
BEFORE UPDATE ON delinquent_account FOR EACH ROW
SET NEW.bucket = CASE
    WHEN NEW.dpd BETWEEN 1 AND 30 THEN 'X30'
    WHEN NEW.dpd BETWEEN 31 AND 60 THEN 'X60'
    WHEN NEW.dpd BETWEEN 61 AND 90 THEN 'X90'
    WHEN NEW.dpd BETWEEN 91 AND 120 THEN 'X120'
    WHEN NEW.dpd BETWEEN 121 AND 180 THEN 'X180'
    WHEN NEW.dpd BETWEEN 181 AND 300 THEN 'NPA'
    WHEN NEW.dpd > 300 THEN 'WRITE_OFF'
    ELSE NEW.bucket END;

CREATE TRIGGER trg_settlement_validate
BEFORE INSERT ON settlement_proposal FOR EACH ROW
SET NEW.haircut_percent = ROUND(
    (NEW.outstanding_amount - NEW.settlement_amount) / NEW.outstanding_amount * 100, 2);

CREATE TRIGGER trg_account_to_legal
AFTER INSERT ON legal_case FOR EACH ROW
UPDATE delinquent_account SET status = 'LEGAL', updated_at = NOW()
WHERE account_id = NEW.account_id AND status = 'ACTIVE';

CREATE TRIGGER trg_account_settled
AFTER UPDATE ON settlement_proposal FOR EACH ROW
UPDATE delinquent_account SET status = 'SETTLED', updated_at = NOW()
WHERE account_id = NEW.account_id AND NEW.status = 'PAID' AND OLD.status != 'PAID';
