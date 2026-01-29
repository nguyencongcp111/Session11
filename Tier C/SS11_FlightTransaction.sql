create table flights(
	flight_id serial primary key,
	flight_name varchar(100),
	available_seat int
);

create table bookings(
	booking_id serial primary key,
	flight_id int references flights(flight_id),
	customer_name varchar(100)
);

insert into flights(flight_name,available_seat) values ('VN123',3),('VN456',2);

--
create or replace procedure order_ticket_flight(
	p_flight_id int,
	p_customer_name varchar(100)
)
language plpgsql
as $$
begin
	update flights set available_seat = available_seat-1 where flight_id = p_flight_id;
	insert into bookings(flight_id,customer_name) values (p_flight_id,p_customer_name);
	
	exception
		when others then
			ROLLBACK;
			raise exception 'Có lỗi xảy ra, không đặt được vé!';
end; $$

-- test
call order_ticket_flight(1,'Nguyễn Văn Cường');

select * from flights;
select * from bookings;

call order_ticket_flight(3,'Nguyễn Văn Công');

call order_ticket_flight(2,'Nguyễn Anh Tuấn');