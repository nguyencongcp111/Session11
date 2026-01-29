CREATE TABLE accounts (
account_id SERIAL PRIMARY KEY,
customer_name VARCHAR(100),
balance NUMERIC(12,2)
);
CREATE TABLE transactions (
trans_id SERIAL PRIMARY KEY,
account_id INT REFERENCES accounts (account_id),
amount NUMERIC(12,2),
trans_type VARCHAR(20), -- 'WITHDRAW' hoặc 'DEPOSIT'
created_at TIMESTAMP DEFAULT NOW()
);

insert into accounts (customer_name, balance) values
('Nguyễn Đức Hải', 36000000.00),
('Vũ Xuân Ngọc', 67000000.00);

CREATE OR REPLACE PROCEDURE upgraded_transaction (
    ut_send_account_id INT,
    ut_received_account_id INT,
    ut_amount NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_balance NUMERIC(12,2);
    v_trans_id_send INT;
    v_trans_id_receive INT;
BEGIN
    SELECT balance INTO v_balance FROM accounts
    WHERE account_id = ut_send_account_id;

    IF v_balance IS NULL OR v_balance < ut_amount THEN
        RAISE EXCEPTION 'Tài khoản không tồn tại hoặc không đủ số dư';
    END IF;

    UPDATE accounts SET balance = balance - ut_amount WHERE account_id = ut_send_account_id;
    UPDATE accounts SET balance = balance + ut_amount WHERE account_id = ut_received_account_id;

    INSERT INTO transactions (account_id, amount, trans_type) 
    VALUES (ut_send_account_id, ut_amount, 'WITHDRAW')
    RETURNING trans_id INTO v_trans_id_send;

    INSERT INTO transactions (account_id, amount, trans_type) 
    VALUES (ut_received_account_id, ut_amount, 'DEPOSIT')
    RETURNING trans_id INTO v_trans_id_receive;

    RAISE NOTICE 'Giao dịch hoàn thành. Mã GD gửi: %, Mã GD nhận: %', v_trans_id_send, v_trans_id_receive;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Giao dịch thất bại: %', SQLERRM;
        ROLLBACK;
END;
$$;

select * from accounts;
select * from transactions;

call upgraded_transaction (1,2,1000000.00);
call upgraded_transaction (2,1,360000000.00);