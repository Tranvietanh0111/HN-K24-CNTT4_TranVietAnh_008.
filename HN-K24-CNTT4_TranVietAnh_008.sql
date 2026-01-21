create database library_management;
use library_management;

create table readers (
    reader_id int auto_increment primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15),
    created_at date default (current_date)
);

create table membership_details (
    membership_id int auto_increment primary key,
    reader_id int not null unique,
    membership_type varchar(20) not null
        check (membership_type in ('standard', 'vip')),
    expiry_date date not null,
    cccd varchar(20) not null unique,
    constraint fk_membership_reader
        foreign key (reader_id)
        references readers(reader_id)
        on delete cascade
);

create table categories (
    category_id int auto_increment primary key,
    category_name varchar(50) not null unique,
    description varchar(255)
);

create table books (
    book_id int auto_increment primary key,
    title varchar(150) not null,
    author varchar(100) not null,
    category_id int not null,
    price decimal(10,2) not null check (price > 0),
    stock int not null check (stock >= 0),
    constraint fk_books_category
        foreign key (category_id)
        references categories(category_id)
        on delete restrict
);

create table loan_records (
    loan_id int auto_increment primary key,
    reader_id int not null,
    book_id int not null,
    loan_date date not null,
    due_date date not null,
    return_date date,
    constraint fk_loan_reader
        foreign key (reader_id)
        references readers(reader_id),
    constraint fk_loan_book
        foreign key (book_id)
        references books(book_id),
    constraint chk_due_after_loan
        check (due_date > loan_date)
);

-- insert readers
insert into readers (reader_id, full_name, email, phone, created_at) values
(1, 'nguyen van a', 'anv@gmail.com', '901234567', '2022-01-15'),
(2, 'tran thi b', 'btt@gmail.com', '912345678', '2022-05-20'),
(3, 'le van c', 'cle@yahoo.com', '922334455', '2023-02-10'),
(4, 'pham minh d', 'dpham@hotmail.com', '933445566', '2023-11-05'),
(5, 'hoang anh e', 'ehoang@gmail.com', '944556677', '2024-01-12');

-- insert membership_details
insert into membership_details (membership_id, reader_id, membership_type, expiry_date, cccd) values
(1, 1, 'standard', '2025-01-15', '123456789'),
(2, 2, 'vip', '2025-05-20', '234567890'),
(3, 3, 'standard', '2024-02-10', '345678901'),
(4, 4, 'vip', '2025-11-05', '456789012'),
(5, 5, 'standard', '2026-01-12', '567890123');

-- insert categories
insert into categories (category_id, category_name, description) values
(1, 'it', 'sach ve cong nghe thong tin va lap trinh'),
(2, 'kinh te', 'sach kinh doanh, tai chinh, khoi nghiep'),
(3, 'van hoc', 'tieu thuyet, truyen ngan, tho'),
(4, 'ngoai ngu', 'sach hoc tieng anh, nhat, han'),
(5, 'lich su', 'sach nghien cuu lich su, van hoa');

-- insert books
insert into books (book_id, title, author, category_id, price, stock) values
(1, 'clean code', 'robert c. martin', 1, 450000, 10),
(2, 'dac nhan tam', 'dale carnegie', 2, 150000, 50),
(3, 'harry potter 1', 'j.k. rowling', 3, 250000, 5),
(4, 'ielts reading', 'cambridge', 4, 180000, 0),
(5, 'dai viet su ky', 'le van huu', 5, 300000, 20);

-- insert loan_records
insert into loan_records (loan_id, reader_id, book_id, loan_date, due_date, return_date) values
(101, 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(102, 2, 2, '2023-12-01', '2023-12-08', '2023-12-05'),
(103, 1, 3, '2024-01-10', '2024-01-17', null),
(104, 3, 4, '2023-05-20', '2023-05-27', null),
(105, 4, 1, '2024-01-18', '2024-01-25', null);

-- gia han them 7 ngay cho phieu muon sach van hoc chua tra
update loan_records lr
join books b on lr.book_id = b.book_id
join categories c on b.category_id = c.category_id
set lr.due_date = date_add(lr.due_date, interval 7 day)
where c.category_name = 'van hoc'
  and lr.return_date is null;

-- xoa cac ho so muon tra da hoan tat va muon truoc 10/2023
set sql_safe_updates = 0;

delete from loan_records
where return_date is not null
  and loan_date < '2023-11-15';

set sql_safe_updates = 1;


-- phần 1
-- câu 1
select b.book_id, b.title, b.price
from books b
join categories c on b.category_id = c.category_id
where c.category_name = 'it'
  and b.price > 200000;

-- câu 2:
select reader_id, full_name, email
from readers
where year(created_at) = 2022
  and email like '%@gmail.com';

-- câu 3
select book_id, title, price
from books
order by price desc
limit 5 offset 2;
-- phần 2
-- câu 1
select lr.loan_id,
       r.full_name,
       b.title,
       lr.loan_date,
       lr.return_date
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null;
-- câu 2
select c.category_name,
       sum(b.stock) as total_stock
from categories c
join books b on c.category_id = b.category_id
group by c.category_name
having sum(b.stock) > 10;
-- câu 3
select r.full_name
from readers r
join membership_details m on r.reader_id = m.reader_id
where m.membership_type = 'vip'
  and not exists (
      select 1
      from loan_records lr
      join books b on lr.book_id = b.book_id
      where lr.reader_id = r.reader_id
        and b.price > 300000
  );
-- phần 4
-- câu 1
create index idx_loan_dates
on loan_records (loan_date, return_date);
-- câu 2
create view vw_overdue_loans as
select lr.loan_id,
       r.full_name,
       b.title,
       lr.loan_date,
       lr.due_date
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null
  and curdate() > lr.due_date;
-- phần 5
-- câu 1
delimiter $$

create trigger trg_after_loan_insert
after insert on loan_records
for each row
begin
    update books
    set stock = stock - 1
    where book_id = new.book_id;
end$$

delimiter ;
-- câu 2
delimiter $$

create trigger trg_prevent_delete_active_reader
before delete on readers
for each row
begin
    if exists (
        select 1
        from loan_records
        where reader_id = old.reader_id
          and return_date is null
    ) then
        signal sqlstate '45000'
        set message_text = 'khong the xoa doc gia vi van con sach chua tra';
    end if;
end$$

delimiter ;
-- phần 6
-- câu 1
delimiter $$

create procedure sp_check_availability (
    in p_book_id int,
    out p_message varchar(50)
)
begin
    declare v_stock int;

    select stock
    into v_stock
    from books
    where book_id = p_book_id;

    if v_stock = 0 then
        set p_message = 'het hang';
    elseif v_stock > 0 and v_stock <= 5 then
        set p_message = 'sap het';
    else
        set p_message = 'con hang';
    end if;
end$$

delimiter ;
-- câu 2
delimiter $$

create procedure sp_return_book_transaction (
    in p_loan_id int
)
begin
    declare v_book_id int;
    declare v_return_date date;

    declare exit handler for sqlexception
    begin
        rollback;
        signal sqlstate '45000'
        set message_text = 'co loi xay ra, rollback giao dich';
    end;

    start transaction;

    select book_id, return_date
    into v_book_id, v_return_date
    from loan_records
    where loan_id = p_loan_id
    for update;

    if v_return_date is not null then
        rollback;
        signal sqlstate '45000'
        set message_text = 'sach da tra roi';
    end if;

    update loan_records
    set return_date = curdate()
    where loan_id = p_loan_id;

    update books
    set stock = stock + 1
    where book_id = v_book_id;

    commit;
end$$

delimiter ;