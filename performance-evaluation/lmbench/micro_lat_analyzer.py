from pathlib import Path
import statistics

def analyze(rd):

    root_dir = Path(rd)

    # root_dir = Path("./raw/lat/authcred")
    # root_dir = Path("./raw/lat/baseline")

    acc = []
    for i in range(19):
        acc.append([])

    for path in root_dir.rglob("*"):
        if path.is_file():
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
                    t1 = line[line.find(': ') + 2:]
                    t2 = t1[:t1.find(' ')]
                    acc[item_indicator].append(float(t2.strip()))
                    if new_item_switch:
                        new_item_switch = False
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
            print("Simple syscall")
        case 1:
            print("Simple read")
        case 2:
            print("Simple write")
        case 3:
            print("Simple stat")
        case 4:
            print("Simple open/close")
        case 5:
            print("Select on 200 fd's")
        case 6:
            print("Signal handler installation")
        case 7:
            print("Signal handler overhead")
        case 8:
            print("AF_UNIX sock stream latency")
        case 9:
            print("Process fork+exit")
        case 10:
            print("Process fork+execve")
        case 11:
            print("getuid")
        case 12:
            print("getgid")
        case 13:
            print("geteuid")
        case 14:
            print("getegid")
        case 15:
            print("setuid")
        case 16:
            print("setgid")
        case 17:
            print("capget")
        case 18:
            print("capset")
        case _:
            return

def main():
    print("Baseline")
    analyze("./raw/lat/baseline")
    print("AuthCred")
    analyze("./raw/lat/authcred")

if __name__ == '__main__':
    main()