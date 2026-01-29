create table customer (
id serial not null primary key,
name varchar(50) not null,
email varchar(100) not null unique,
phone varchar(15),
address varchar(200)
);

create type operation_type as enum ('INSERT', 'UPDATE', 'DELETE');

create table customer_log (
id serial primary key,
customer_id int references customer(id),
operation operation_type not null,
old_data jsonb,
new_data jsonb,
changed_by int default 1,
change_time timestamp default current_timestamp
);

create or replace function f_customer_log()
returns trigger as $$
begin
	declare data_old jsonb := "{id:"+old_id+",name:"+old_name+",email:"+old_email+",phone"
	if
end;
$$ language plpgsql;