create table accounts (
	account_id serial primary key,
	customer_name varchar(100),
	balance numeric(12,2)
);

create table transactions (
	trans_id serial primary key,
	account_id int references accounts(account_id),
	amount numeric(12,2),
	trans_type varchar(20) check (trans_type in ('DEPOSIT', 'WITHDRAW')),
	created_at timestamp default now()
);

insert into accounts (customer_name, balance) values
('Nguyen Van A', 5000000.00),
('Tran Thi B', 3000000.00),
('Le Van C', 10000000.00);

insert into transactions (account_id, amount, trans_type) values
(1, 1000000.00, 'DEPOSIT'),
(1, 500000.00, 'WITHDRAW'),
(2, 700000.00, 'DEPOSIT'),
(3, 2000000.00, 'WITHDRAW');

select * from accounts;
select * from transactions;

create or replace procedure transaction_account(
	p_account_id int,
	p_amount numeric
)
language plpgsql
as $$
declare
	p_balance int;
begin
	-- Kiểm tra balance
	select balance into p_balance from accounts where account_id = p_account_id;
	if p_balance < p_amount
	then raise exception 'Số dư không đủ!'; end if;
	-- Kiểm tra tài khoản
	if not found then raise exception 'Tài khoản id = % không tồn tại', p_account_id; end if;
	-- Nếu đủ, trừ số dư
	update accounts set balance = balance - p_amount
	where account_id = p_account_id;
	-- Ghi vào bảng transactions
	insert into transactions (account_id, amount, trans_type) values (
		p_account_id,
		p_amount,
		'WITHDRAW'
	);
	
	exception
		when others then
			rollback;
			raise;
end;
$$;

call transaction_account (1, 500000.00);

-- Cố ý lỗi
call transaction_account (10, 1000000.00);