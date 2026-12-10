def main():
    f = open('./sample_ring_buf.txt', 'r')
    repeat_canary = 0
    repeat_task = 0
    repeat_cred = 0
    repeat_sac = 0
    repeat_task_cred = 0
    repeat_task_cred_sac = 0
    set_canary = set()
    set_task = set()
    set_cred = set()
    set_sac = set()
    set_task_cred = set()
    set_task_cred_sac = set()
    counter = 0
    for line in f:
        line = line[line.find('] ') + 2:]
        if 'Stack canary' in line:
#            print(line[20:38])
            sl = line[20:]
            t = int(sl[:sl.find(' ')], 16)
            if t in set_canary:
                repeat_canary += 1
            else:
                set_canary.add(t)
        elif 'sac=' in line:
 #           print(line[16:32])
 #           print(line[39:55])
 #          print(line[61:77])
            counter += 1
            sl = line[16:]
            task_cred = sl
            t = int(sl[:sl.find(',')], 16)
            if t in set_task:
                repeat_task += 1
            else:
                set_task.add(t)
            sl = line[39:]
            task_cred += sl
            task_cred_sac = task_cred
            t = int(sl[:sl.find(',')], 16)
            if t in set_cred:
                repeat_cred += 1
            else:
                 set_cred.add(t)
            sl = line[61:]
            task_cred_sac += sl
            t = int(sl[:sl.find('(')], 16)
            if t in set_sac:
                repeat_sac += 1
            else:
                set_sac.add(t)

            if task_cred in set_task_cred:
                repeat_task_cred += 1
            else:
                set_task_cred.add(task_cred)
            if task_cred_sac in set_task_cred_sac:
                repeat_task_cred_sac += 1
            else:
                set_task_cred_sac.add(task_cred_sac)

    f.close()
    print("counter=" + str(counter))
    print("repeated_canary=" + str(repeat_canary))
    print("repeat_task=" + str(repeat_task))
    print("repeat_cred=" + str(repeat_cred))
    print("repeat_sac=" + str(repeat_sac))
    print("repeat_task_cred=" + str(repeat_task_cred))
    print("repeat_task_cred_sac=" + str(repeat_task_cred_sac))
#    print(set_canary)
#    print(set_task)
#    print(set_cred)
#    print(set_sac)


if __name__ == '__main__':
    main()
