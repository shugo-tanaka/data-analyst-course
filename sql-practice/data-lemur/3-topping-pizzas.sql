/*
You’re a consultant for a major pizza chain that will be running a promotion where all 3-topping pizzas will be sold for a fixed price, and are trying to understand the costs involved.

Given a list of pizza toppings, consider all the possible 3-topping pizzas, and print out the total cost of those 3 toppings. Sort the results with the highest total cost on the top followed by pizza toppings in ascending order.

Break ties by listing the ingredients in alphabetical order, starting from the first ingredient, followed by the second and third.
*/
SELECT
  CONCAT(pt.topping_name,',',pt2.topping_name,',',pt3.topping_name) as pizza,
  pt.ingredient_cost + pt2.ingredient_cost + pt3.ingredient_cost as total_cost
FROM pizza_toppings as pt
JOIN pizza_toppings as pt2
ON pt.topping_name < pt2.topping_name
JOIN pizza_toppings as pt3
ON pt2.topping_name < pt3.topping_name
ORDER BY 2 DESC, 1
