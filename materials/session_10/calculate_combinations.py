def factorial(n):
    fac = 1
    for i in range(1, n + 1):
        fac = fac * i
    return fac

def combinations(n, k):
    # Note: "/" returns the same result as a float
    return factorial(n) // (factorial(n - k) * factorial(k))

n = int(input("Enter n: "))
k = int(input("Enter k: "))
print("Combinations =", combinations(n, k))
