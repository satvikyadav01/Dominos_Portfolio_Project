Clean Dominos /Store/ Ecomerce database..

--Step 1- To check of duplicates

--method 1

Delete from customers
where custId not in(
select min(custId)
from orders
group by email
);

-- method 2

Delete from customers
where custId in (
select custId
from(select custId,
                     row_number() over (partition by email order by custId) as rn
) t
where t.rn>1
);
--Step 2- Check for Null values
--Step 3- Treating null values
--Step 4- Handling null values
select * from customers;
select count(*) from customers where
phone is not null
or
first_name is not null;

select * from order_details where quantity < 1;
update order_details set quantity = 0 where quantity < 1;

--Step 5- Fixing Inconsistent Dates Formats and invalid Dates

select * from orders;
select * from orders where order_date is null;

select order_id,order_date
from orders
where order_date !~ '^(19|20)\d\d-(0[1-9]1[0-2])-(0[1-9]|[12][0-9]3[01]$)';
--Step 6- Fixing invalid Email addresses

--Step 7- Checking the datatype

select * from customers

select min(custId)
     from customers
	 group by email;


--method 1

Delete from customers
where custId not in(
select min(custId)
from orders
group by email
);

-- method 2

Delete from customers
where custId in (
select custId
from(select custId,
                     row_number() over (partition by email order by custId) as rn
) t
where t.rn>1
);


