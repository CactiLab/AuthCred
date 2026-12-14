import statistics

def main():
    path = './raw/authcred.txt'
    # path = './raw/baseline.txt'
    acc = []
    for i in range(10):
        acc.append([])
    f = open(path)
    line_number = 1
    for line in f:
        if line_number >= 9 and line_number <= 18:
            t1 = line[line.find(':') + 1:].strip()
            t2 = t1[:t1.find(':')].strip()
            acc[line_number - 9].append(float(t2.strip()))
        line_number += 1
        if line_number == 34:
            line_number = 1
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


if __name__ == '__main__':
    main()
