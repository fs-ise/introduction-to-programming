# Implementation alternative 1
sl = []
item = input("Insert list item: ")
while item != "":
    sl.append(item)
    item = input("Insert list item: ")
for i in sl:
    print(i)

# Implementation alternative 2
sl = []
item = "x"
while item != "":
    item = input("Insert list item: ")
    if item != "":
        sl.append(item)
for i in sl:
    print(i)

# Implementation alternative 3
sl = []
item = "x"
while item != "":
    item = input("Insert list item: ")
    if item == "":
        break
    sl.append(item)
for i in sl:
    print(i)
