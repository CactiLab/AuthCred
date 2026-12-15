import statistics

def analyze(path):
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

    # print(acc)

    counter = 0
    res = []
    for l in acc:
        print(str(counter))
        print_label(counter)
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

def print_label(index):
    match index:
        case 0:
            print("NUMERIC SORT")
        case 1:
            print("STRING SORT")
        case 2:
            print("BITFIELD")
        case 3:
            print("FP EMULATION")
        case 4:
            print("FOURIER")
        case 5:
            print("ASSIGNMENT")
        case 6:
            print("IDEA")
        case 7:
            print("HUFFMAN")
        case 8:
            print("NEURAL NET")
        case 9:
            print("LU DECOMPOSITION")

def main():
    print("Baseline")
    analyze('./raw/baseline.txt')
    print("AuthCred")
    analyze('./raw/authcred.txt')

if __name__ == '__main__':
    main()
