create table ss12_lt4.products
(
    product_id serial primary key,
    name       varchar(50),
    stock      int,
    price      numeric
);


create table ss12_lt4.orders
(
    order_id     serial primary key,
    product_id   int references ss12_lt4.products (product_id),
    quantity     int,
    total_amount numeric -- quantity.price
);

insert into ss12_lt4.products(product_id, name, stock, price)
values (1, 'Laptop', 10, 2000.14);

create or replace function ss12_lt4.before_insert_orders()
    returns trigger
as
$$
declare
    p_stock int;
    p_price numeric;
begin
    select stock, price into p_stock, p_price from ss12_lt4.products where product_id = new.product_id;
    if new.quantity > p_stock then
        raise exception 'Không đủ số lượng sản phẩm';
    end if;

    update ss12_lt4.products
    set stock = stock - new.quantity
    where product_id = new.product_id;

    new.total_amount = new.quantity * p_price;

    return new;
end;
$$ language plpgsql;

create or replace trigger trg_before_insert_orders before insert on ss12_lt4.orders
    for each row execute function ss12_lt4.before_insert_orders();

insert into ss12_lt4.orders (product_id, quantity)
values (1, 4);