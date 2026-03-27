# ~/.script/myjob.sh
USER_NAME="<YOUR_USERNAME>"

myjob() {
    local usr=${USER_NAME:-$USER}
    local target_user="$usr"
    local filter_cmd=""
    local filter_gpu=""
    local watch_mode=0
    local pass_args="" 
    local show_all=0 

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -w|--watch) watch_mode=1; shift ;; 
            -c|--cmd) filter_cmd="$2"; pass_args="$pass_args -c $2"; shift 2 ;;
            -i|--id) filter_gpu="$2"; pass_args="$pass_args -i $2"; shift 2 ;; 
            -a|--all) show_all=1; pass_args="$pass_args -a"; shift ;;  
            -*)       echo -e "\033[31mUnknown parameter: $1\033[0m"; return 1 ;;
            *)        target_user="$1"; pass_args="$pass_args $1"; shift ;;
        esac
    done

    if [ "$watch_mode" -eq 1 ]; then
        watch -n 1 -c "bash -c 'source ~/.script/myjob.sh && myjob $pass_args'"
        return 0
    fi

    local kill_pids="" 
    local gpu_found_pids="" 
    local gpu_task_count=0
    local cpu_task_count=0
    local FMT_HDR_GPU="%-8s %-8s %-5s %-8s %-12s %-8s %-10s %-8s %-43s\033[1;37;42m GPU Tasks \033[0m\n"
    local FMT_HDR_CPU="%-8s %-8s %-4s %-4s %-9s %-9s %-3s %-6s %-6s %-8s %-43s\033[1;37;44m CPU Tasks \033[0m\n"
    local FMT_ROW_GPU="\033[1;33m%-8s\033[0m %-8s \033[1;36m%-5s\033[0m %-8s %-12s %-8s %-10s %-8s %-54s\n"
    local FMT_ERR_GPU="\033[0;31m%-8s %-8s %-5s %-8s %-12s %-8s %-10s %-8s %-54s\033[0m\n"
    local FMT_DIM_GPU="\033[90m%-8s %-8s %-5s %-8s %-12s %-8s %-10s %-8s %-54s\033[0m\n" # 新增：暗灰色用于褪色显示其他用户
    local FMT_IDLE_GPU="\033[30m%-8s %-8s \033[1;32m%-5s\033[0;30m %-8s %-12s %-8s %-10s %-8s %-54s\033[0m\n"
    local FMT_ROW_CPU="\033[1;33m%-8s\033[0m %-8s %-4s %-4s %-9s %-9s %-3s \033[1;32m%-6s\033[0m %-6s %-8s %-54s\n"
    local FMT_ERR_CPU="\033[0;31m%-8s %-8s %-4s %-4s %-9s %-9s %-3s %-6s %-6s %-8s %-54s\033[0m\n"

    local gpu_info=$(nvidia-smi --query-gpu=uuid,index,temperature.gpu,power.draw,utilization.gpu --format=csv,noheader 2>/dev/null | tr -d ' ')
    local gpu_apps=$(nvidia-smi --query-compute-apps=gpu_uuid,pid,used_memory --format=csv,noheader 2>/dev/null | tr -d ' ')

    echo -ne "\n\033[30;47m"
    printf "$FMT_HDR_GPU" "PID" "USER" "GPU" "TEMP" "POWER" "UTIL" "GPU_MEM" "TIME+" "COMMAND"

    while IFS=',' read -r uuid g_idx g_temp_val g_pwr g_util; do
        if [ -n "$filter_gpu" ] && [ "$g_idx" != "$filter_gpu" ]; then continue; fi

        local g_temp="${g_temp_val}C"
        local has_process=0
        
        local target_procs=""
        local other_procs=""

        while IFS=',' read -r app_uuid pid mem; do
            if [ "$app_uuid" == "$uuid" ]; then
                has_process=1
                p_owner=$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')
                p_cmd_full=$(ps -p "$pid" -o args= 2>/dev/null)
                if [ -n "$filter_cmd" ] && [[ ! "$p_cmd_full" == *"$filter_cmd"* ]]; then continue; fi
            
                if [ "$p_owner" == "$target_user" ]; then
                    target_procs="${target_procs}${pid}:${mem}:${p_owner}\n"
                else
                    other_procs="${other_procs}${pid}:${mem}:${p_owner}\n"
                fi
            fi
        done <<< "$gpu_apps"

        local procs_to_print=""

        if [ -n "$target_procs" ]; then
            procs_to_print="$target_procs"
            if [ "$show_all" -eq 1 ] && [ -n "$other_procs" ]; then
                procs_to_print="${target_procs}${other_procs}"
            fi
        elif [ "$show_all" -eq 1 ] && [ -n "$other_procs" ]; then
            procs_to_print="$other_procs"
        fi

        if [ -n "$procs_to_print" ]; then
            while IFS=':' read -r pid mem p_owner; do
                [ -z "$pid" ] && continue
                p_cmd_full=$(ps -p "$pid" -o args= 2>/dev/null)
                gpu_found_pids="${gpu_found_pids}${pid}\n"
                p_cmd=$(echo "$p_cmd_full" | cut -c 1-51)
                read -r p_user p_time <<< $(ps -p "$pid" -o user=,time= 2>/dev/null)
                
                if [ "$p_owner" == "$target_user" ]; then
                    if [ -n "$g_temp_val" ] && [ "$g_temp_val" -ge 80 ] 2>/dev/null; then
                        printf "$FMT_ERR_GPU" "$pid" "$p_user" "$g_idx" "$g_temp" "$g_pwr" "$g_util" "$mem" "$p_time" "$p_cmd..."
                        [ "$p_user" == "$usr" ] && kill_pids="$kill_pids $pid"
                    else
                        printf "$FMT_ROW_GPU" "$pid" "$p_user" "$g_idx" "$g_temp" "$g_pwr" "$g_util" "$mem" "$p_time" "$p_cmd..."
                    fi
                else
                    printf "$FMT_DIM_GPU" "$pid" "$p_user" "$g_idx" "$g_temp" "$g_pwr" "$g_util" "$mem" "$p_time" "$p_cmd..."
                fi
                gpu_task_count=$((gpu_task_count + 1))
            done <<< "$(echo -e "$procs_to_print")"
        fi

        if [ "$has_process" -eq 0 ] && [ "$show_all" -eq 1 ]; then
            printf "$FMT_IDLE_GPU" "-" "None" "$g_idx" "$g_temp" "$g_pwr" "$g_util" "0MiB" "-" "[IDLE]"
            gpu_task_count=$((gpu_task_count + 1))
        fi
    done <<< "$gpu_info"

    [ "$gpu_task_count" -eq 0 ] && printf "\n\033[1m%50s\033[0m\n" "None"

    echo -ne "\n\033[30;47m"
    printf "$FMT_HDR_CPU" "PID" "USER" "PR" "NI" "VIRT" "RES" "S" "%CPU" "%MEM" "TIME+" "COMMAND"
    
    local ps_opts="-u $target_user"
    [ "$show_all" -eq 1 ] && ps_opts="-e"
    
    local top_15_pids=""
    if [ -n "$filter_cmd" ]; then
        top_15_pids=$(ps $ps_opts --sort=-%cpu --no-headers -o pid,args 2>/dev/null | grep "$filter_cmd" | head -n 15 | awk '{print $1}')
    else
        top_15_pids=$(ps $ps_opts --sort=-%cpu --no-headers -o pid 2>/dev/null | head -n 15 | awk '{print $1}')
    fi
    
    local query_pids=$(echo -e "${gpu_found_pids}\n${top_15_pids}" | grep -oE '[0-9]+' | sort -u | tr '\n' ',' | sed 's/,$//')
    
    if [ -n "$query_pids" ]; then
        while read -r p_pid p_user p_pr p_ni p_vsz p_rss p_s p_cpu p_mem p_time p_cmd_full; do
            p_cmd=$(echo "$p_cmd_full" | cut -c 1-51)
            is_abnormal=0
            [[ "$p_s" == *"Z"* ]] && is_abnormal=1
            p_cpu_int=${p_cpu%.*}
            [ -n "$p_cpu_int" ] && [ "$p_cpu_int" -ge 2000 ] 2>/dev/null && is_abnormal=1

            if [ "$is_abnormal" -eq 1 ]; then
                printf "$FMT_ERR_CPU" "$p_pid" "$p_user" "$p_pr" "$p_ni" "$p_vsz" "$p_rss" "$p_s" "$p_cpu" "$p_mem" "$p_time" "$p_cmd..."
                [ "$p_user" == "$usr" ] && kill_pids="$kill_pids $p_pid"
            else
                printf "$FMT_ROW_CPU" "$p_pid" "$p_user" "$p_pr" "$p_ni" "$p_vsz" "$p_rss" "$p_s" "$p_cpu" "$p_mem" "$p_time" "$p_cmd..."
            fi
            cpu_task_count=$((cpu_task_count + 1))
        done < <(ps -p "$query_pids" --sort=-%cpu --no-headers -o pid,user,pri,ni,vsz,rss,stat,pcpu,pmem,time,args 2>/dev/null)
    fi

    [ "$cpu_task_count" -eq 0 ] && printf "\033[1m%66s\033[0m\n" "None"

    if [ -n "$kill_pids" ]; then
        clean_pids=$(echo "$kill_pids" | tr ' ' '\n' | sort -u | tr '\n' ' ' | sed 's/^ *//;s/ *$//')
        echo -e "\n\033[1;37;41m Warning: Detected abnormal processes! \033[0m"
        echo -e "If you need to force clean, please copy and execute the following command:"
        echo -e "\033[1;33mkill -9 $clean_pids\033[0m\n"
    fi
}