import statistics

def one_file(path):
    acc = []
    f = open(path)
    for line in f:
        if line.strip() == '':
            continue
        if 'Requests per second:' in line:
            t1 = line[line.find(':') + 1:].strip()
            t2 = t1[:t1.find(' ')].strip()
            acc.append(float(t2))
    f.close()
    return acc

def print_res(label, l):
    print(label)
    print(l)
    print("len=" + str(len(l)))
    mean = statistics.mean(l)
    print("mean: " + str(mean))
    print("stdev: " + str(statistics.stdev(l)))
    print("unit: ms")
    print()
    return mean

def analyze(root_dir, system_name):
    mean_list = []
    file_name = 'httpd_1000_1000'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    file_name = 'httpd_1000_10'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    file_name = 'httpd_1000_1'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    file_name = 'httpd_500_1000'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    file_name = 'httpd_500_10'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    file_name = 'httpd_500_1'
    m = print_res(system_name + ' ' + file_name, one_file(root_dir + '/' + file_name + '.txt'))
    mean_list.append(m)
    print("mean: " + str(mean_list))

def main():
    analyze('./raw/baseline', "Baseline")
    analyze('./raw/authcred', "AuthCred")

if __name__ == '__main__':
    main()
