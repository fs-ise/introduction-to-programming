n = int(input("How many numbers do you want to enter: "))
numbers = []
for i in range(n):
    numbers.append(int(input("Enter number: ")))
sum_overall = 0
for i in range(n):
    sum_overall = sum_overall + numbers[i]
average = sum_overall / n
print("The average is: ", average)
