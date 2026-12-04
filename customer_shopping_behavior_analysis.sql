 CREATE DATABASE customer_behavior;
USE customer_behavior;
select * from customer limit 20;

-- Q1. What is the total revenue genarated by male vs. female customers? 
		
        select gender,
               sum(purchase_amount) as Total_Revenue
		from customer
		group by gender;

-- Q2. Which customers used a discount but still spent more than the average purchase amount
        
        select customer_id,
			   purchase_amount 
        from customer 
        where discount_applied = "yes" and purchase_amount > ( select avg(purchase_amount) from customer);

-- Q3. Which are the top 5 products with the highest average review rating?
        
        select item_purchased, 
               round(avg(review_rating),2) as Average_Review_Rating
        from customer 
        group by item_purchased 
        order by Average_Review_Rating desc 
        limit 5;
        
-- Q4. Compare the averages purchase Amounts between Standard and Express Shipping?
        
        select shipping_type,
               round(avg(purchase_amount),2) as Average_Purchase_Amount 
        from customer
        where shipping_type in ("Standard","Express")
        group by shipping_type;
        
-- Q5. Do subscribed customers spend more? Compare average spend and total revenue between scbscribers and non-subscribers?

        select subscription_status,
               count(*) as Total_Customers,
			   round(avg(purchase_amount),2) as Average_Spend,
               round(sum(purchase_amount),2) as Total_Revenue
		from customer 
        group by subscription_status;
        
-- Q6. Which 5 products have the highest percentage of purchases with discount applied?
      
        select item_purchased,
               round(sum(case when discount_applied  = 'yes' then 1 else 0 end)/count(*) * 100,2) as Discount_Rate
		from customer 
        group by item_purchased 
        order by Discount_Rate desc
        limit 5;
        
-- Q7. Segment customers into New, Returning , and Loyal based on their 
--     total number of previous purchases, and show the count of each segment.

        with customer_type as (
				select customer_id,
					   previous_purchases,
					   case 
							when previous_purchases = 1 then "New"
							when previous_purchases between 2 and 10  then "Returning"
							else  "Loyal"
						end as Customer_Segment
				from customer
                )
                
        select customer_segment,
               count(distinct customer_id) as Number_of_customers
		from customer_type 
        group by customer_segment;
       
-- Q8. What are the top 3 most purchased products within each category?

        with Item_count as (
                select category,
                       item_purchased,
                       count(*) as Total_orders,
                       row_number() over(partition by category order by count(*) desc) as Item_rank
				from customer
                group by category,item_purchased
                )
                
		select Item_rank,
               category,
               item_purchased,
               Total_orders
		from Item_count
        where item_rank <= 3
        order by category, Item_rank;
             
-- Q9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?

        select subscription_status,
               count(distinct customer_id) as Repeat_Buyers
		from customer
        where previous_purchases > 5
        group by subscription_status;
        
-- Q10. What is the revenue contribution of each age group?

        select age_group,
               sum(purchase_amount) as Total_Revenue
		from customer
        group by age_group
        order by Total_Revenue desc;
        
-- Q11. Which product category has the highest number of purchases?

        select category,
               count(*) as Total_purchases
		from customer
        group by category 
        order by Total_purchases desc;
        
-- Q12. Which payment method is most preferred by customers?

        select payment_method,
               count(*) as Total_purchases
		from customer 
        group by payment_method
        order by Total_purchases desc;
        
-- Q13. Which season has the highest average purchase amount?

	    select season,
               round(avg(purchase_amount),2) as Average_Purchase_Amount
		from customer
        group by season 
        order by Average_Purchase_Amount desc;
        
-- Q14. Which products have an average review rating below the overall average rating?

       select item_purchased,
              round(avg(review_rating),2) as Average_Rating
	   from customer 
       group by item_purchased
       having avg(review_rating) < ( 
                             select avg(review_rating) 
                             from customer 
                             )
	  order by Average_Rating asc;
      
-- Q15. What percentage of customers are repeat buyers?

      select count(distinct customer_id ) as Total_Customers,
             count(distinct case 
					when previous_purchases > 1 then customer_id 
                    end ) as Repeat_Customers,
			round(count(distinct case 
                        when previous_purchases > 1 then customer_id 
                        end ) * 100.0
					    / count(distinct customer_id ),2) as Repeat_Customer_Percentage
	  from customer;
      
      
      SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT customer_id) AS Unique_Customers
FROM customer;