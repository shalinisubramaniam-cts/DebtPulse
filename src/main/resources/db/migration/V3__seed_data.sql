INSERT INTO users (user_id,full_name,email,password_hash,role,branch_id,status) VALUES
('U01','Arjun Sharma','agent@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','COLLECTIONS_AGENT','B01','ACTIVE'),
('U02','Priya Nair','field@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','FIELD_OFFICER','B01','ACTIVE'),
('U03','Vikram Reddy','legal@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','LEGAL_OFFICER','B01','ACTIVE'),
('U04','Kavitha Menon','so@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','SETTLEMENT_OFFICER','B01','ACTIVE'),
('U05','Suresh Babu','l1@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L1_APPROVER','B01','ACTIVE'),
('U06','Rekha Iyer','l2@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L2_APPROVER','B01','ACTIVE'),
('U07','Dinesh Kumar','l3@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L3_APPROVER','B01','ACTIVE'),
('U08','Rajesh Kumar','pm@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','PORTFOLIO_MANAGER','B01','ACTIVE'),
('U09','Sunita Patel','admin@dp.com','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','ADMIN','B01','ACTIVE');
INSERT INTO delinquent_account (account_id,loan_ref,borrower_name,phone,address,principal_amount,total_overdue,dpd,status,assigned_agent_id) VALUES
('A01','LN-2024-1001','Mohan Das','9876543210','14 MG Road Chennai',450000,67500,35,'ACTIVE','U01'),
('A02','LN-2024-1002','Sunita Rao','9876543211','22 Anna Nagar Chennai',280000,56000,72,'ACTIVE','U01'),
('A03','LN-2024-1003','Ramesh Iyer','9876543212','7 Besant Nagar Chennai',650000,195000,95,'ACTIVE','U01'),
('A04','LN-2024-1004','Lakshmi Devi','9876543213','3 T Nagar Chennai',180000,72000,128,'ACTIVE','U01'),
('A05','LN-2024-1005','Karthik Balan','9876543214','55 Adyar Chennai',920000,460000,185,'ACTIVE','U01');
INSERT INTO settlement_proposal (proposal_id,account_id,officer_id,outstanding_amount,settlement_amount,payment_deadline,required_level,current_step,status,notes) VALUES
('SP01','A03','U04',195000,140000,'2024-07-15','L3','L1','PENDING_APPROVAL','Borrower agreed. Gold asset verified.');
INSERT INTO approval_step (step_id,settlement_id,level,approver_id,decision) VALUES
('AS01','SP01','L1','U05','PENDING'),
('AS02','SP01','L2','U06','PENDING'),
('AS03','SP01','L3','U07','PENDING');
INSERT INTO notification (notif_id,user_id,message,category,status,link) VALUES
(UUID(),'U05','ACTION REQUIRED: Settlement SP01 awaits your L1 approval.','SETTLEMENT','UNREAD','approval-queue'),
(UUID(),'U06','UPCOMING: Settlement SP01 needs your L2 approval after L1.','SETTLEMENT','UNREAD','approval-queue'),
(UUID(),'U07','UPCOMING: Settlement SP01 needs your L3 final approval.','SETTLEMENT','UNREAD','approval-queue');