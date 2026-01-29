CREATE TABLE accounts (
account_id SERIAL PRIMARY KEY,
owner_name VARCHAR(100),
balance NUMERIC(10,2)
);
INSERT INTO accounts (owner_name, balance)
VALUES ('A', 500.00), ('Β', 300.00);

create or replace procedure basic_transaction(
	bt_send_account_id INT,
	bt_received_account_id INT,
	bt_amount numeric(10,2)
)
language plpgsql
as $$
begin
	update accounts set balance = balance - bt_amount where account_id = bt_send_account_id;
	if not found then
	rollback;
	raise notice 'Không thể giao dịch.';
	return;
	end if;
	
	update accounts set balance = balance + bt_amount where account_id = bt_received_account_id;
	if not found then
	rollback;
	raise notice 'Không thể giao dịch.';
	return;
	end if;

	commit;
	raise notice 'Giao dịch thành công!';
end;
$$;

call basic_transaction (1, 2, 100);
call basic_transaction (2, 3, 100);

select * from accounts;