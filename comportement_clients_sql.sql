select * from customer;

-- Revenue total generé par les clients hommes vs femmes 
select gender, SUM(purchase_amount) as revenue
FROM customer 
GROUP BY gender;

-- Clients qui ont utilisé une reduction mais dépensent plus que la moyenne des montant d'achats
SELECT customer_id, purchase_amount FROM customer
WHERE discount_applied = 'Yes' 
AND  purchase_amount >= (
	SELECT AVG(purchase_amount) FROM customer 
);

-- Top 5 des produits avec la note moyenne la plus élevée
SELECT item_purchased, ROUND(CAST(AVG(review_rating) AS NUMERIC), 2) AS note_moyenne 
FROM customer
GROUP BY item_purchased
ORDER BY note_moyenne DESC 
LIMIT 5;

-- Comparer le montant moyen des achats entre la livraison standard et express
SELECT shipping_type, ROUND(AVG(purchase_amount), 2)
FROM customer
WHERE shipping_type in ('Express', 'Standard')
GROUP BY shipping_type;

-- Les clients abonnés dépensent-ils plus ?
-- Comparez la dépense moyenne et le chiffre d'affaires total entre les abonnés et les non-abonnés
SELECT subscription_status, COUNT(customer_id) as total_customers,
ROUND(AVG(purchase_amount), 2) as depense_moyenne, SUM(purchase_amount) as CA_total
FROM CUSTOMER
GROUP BY subscription_status;

-- Quels sont les 5 produits qui ont le pourcentage le plus élevé d'achats avec des réductions appliquées
SELECT item_purchased, ROUND(100*SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*), 2) as discount_rate
from customer
group by item_purchased 
order by discount_rate desc
limit 5;

-- Segmenter les clients en Nouveaux, Récurrents et Fidèles selon
--leur nombre total d'achats précédents et montrer le nombre de chaque segment
WITH customer_type as (
SELECT customer_id, previous_purchases,
CASE WHEN previous_purchases = 1 THEN 'New'
	WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
	ELSE 'Loyal'
	END AS customer_segment
from customer
)
select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment;

-- Quels sont les 3 produits les plus achetés dans chaque catégorie
WITH item_counts as (
SELECT category, item_purchased, COUNT(customer_id) as total_orders,
ROW_NUMBER() over(partition by category order by count(customer_id)DESC) as item_rank
FROM customer
GROUP BY category, item_purchased
)
SELECT item_rank, item_purchased, category, total_orders
FROM item_counts
WHERE item_rank <=3;

--Q9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
SELECT subscription_status,
       COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

--Q10. What is the revenue contribution of each age group? 
SELECT 
    age_group,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue desc;




