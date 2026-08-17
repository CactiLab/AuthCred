from pathlib import Path
import statistics

# Define the root directory to search
root_dir = Path("./results/bw/baseline")
# root_dir = Path("./debug")

acc = []
for i in range(6):
    acc.append([])

# rglob("*") finds everything recursively
for path in root_dir.rglob("*"):
    if path.is_file():  # Filter to ensure it's a file, not a directory
        print(path)
        f = open(path)
        new_item_switch = False
        loop_counter = 0
        item_indicator = 0
        for line in f:
            if line.strip() == '':
                continue
            if 'running loop #' in line:
                new_item_switch = True
                loop_counter += 1
                item_indicator = 0
            elif '-----' in line:
                new_item_switch = True
                item_indicator += 1
            else:
                if item_indicator in [4, 5]:
                    t1 = line[line.find(': ') + 2:]
                    t2 = t1[:t1.find(' ')]
                    acc[item_indicator].append(float(t2.strip()))
                else:
                    t1 = line[line.find(' ') + 1:]
                    if ' ' in t1:
                        t1 = t1[:t1.find(' ')].strip()
                    acc[item_indicator].append(float(t1.strip()))
                if new_item_switch:
                    new_item_switch = False
        f.close()

print(acc)

counter = 0
res = []
for l in acc:
    print(str(counter))
    counter += 1
    if len(l) == 0:
        res.append(None)
        continue
    print("len=" + str(len(l)))
    print("mean: " + str(statistics.mean(l)))
    print("stdev: " + str(statistics.stdev(l)))
    print()
    res.append(statistics.mean(l))
print(res)
