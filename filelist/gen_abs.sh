#!/bin/bash
# Standalone Bash 3.2+ filelist exporter; no Tcl/Python dependency.
set -euo pipefail

usage() {
    echo '用法：./gen_abs.sh <输入.f>'
    echo '示例：./gen_abs.sh dig_top.f'
    echo '示例：./gen_abs.sh jwq79825_fpga.f'
    echo '输出：输入文件旁的 <名字>.abs.f；已有输出会原子替换。'
    echo '相对条目以本脚本所在 filelist 的上一级（工程根目录）为准。'
    echo '展开 -f，支持 +incdir+、-v、.sv/.v 和 +define+，按首次出现顺序去重。'
    echo '支持空行、整行 # 或 // 注释和 CRLF；拒绝变量、空白路径及未知选项。'
    echo '导出文件不随工程迁移；移动工程或换机器后请重新生成。'
}
die() { echo "错误：$*" >&2; exit 1; }
if [[ ${1:-} == --help || ${1:-} == -h ]]; then usage; exit 0; fi
[[ $# == 1 ]] || { usage >&2; exit 2; }
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
project_root=$(cd -- "$script_dir/.." && pwd -P)
input=$1
if [[ ! -f $input && $input != */* ]]; then input=$script_dir/$input; fi
[[ -f $input ]] || die "输入文件不存在：$input"
input=$(cd -- "$(dirname -- "$input")" && pwd -P)/$(basename -- "$input")
[[ $input == *.f && $input != *.abs.f ]] || die '输入必须是源 .f，不能是 .abs.f'
output=${input%.f}.abs.f
[[ ! -L $output && ! -d $output ]] || die "输出不能是软链接或目录：$output"
temporary=$(mktemp "${output}.tmp.XXXXXX")
trap 'rm -f -- "$temporary"' EXIT
seen_files=()
active_files=()
seen_lines=()
count=0

trim() {
    trimmed=$1
    trimmed="${trimmed#"${trimmed%%[![:space:]]*}"}"
    trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"
}
resolve() {
    local name=$1 kind=$2
    [[ -n $name && $name != *[[:space:]]* && $name != *'$'* && $name != *'`'* && $name != *'"'* && $name != *"'"* ]] || die "不支持的路径：$name"
    if [[ $name != /* ]]; then name=$project_root/$name; fi
    if [[ $kind == dir ]]; then
        [[ -d $name ]] || die "目录不存在：$name"
        resolved=$(cd -- "$name" && pwd -P)
    else
        [[ -f $name ]] || die "文件不存在：$name"
        resolved=$(cd -- "$(dirname -- "$name")" && pwd -P)/$(basename -- "$name")
    fi
    [[ $resolved != *[[:space:]]* ]] || die "绝对路径包含空白，无法跨工具可靠导出：$resolved"
}
emit() {
    local value=$1 item
    for item in "${seen_lines[@]+"${seen_lines[@]}"}"; do
        [[ $item != "$value" ]] || return 0
    done
    seen_lines+=("$value")
    printf '%s\n' "$value" >> "$temporary"
    count=$((count + 1))
}
read_list() {
    local path=$1 item raw line child rest directory
    for item in "${active_files[@]+"${active_files[@]}"}"; do
        [[ $item != "$path" ]] || die "循环 -f 引用：$path"
    done
    for item in "${seen_files[@]+"${seen_files[@]}"}"; do
        [[ $item != "$path" ]] || return 0
    done
    seen_files+=("$path")
    active_files+=("$path")
    while IFS= read -r raw || [[ -n $raw ]]; do
        trim "$raw"; line=$trimmed
        case "$line" in
            ''|'#'*|'//'*) continue ;;
            -f[[:space:]]*)
                trim "${line:2}"; child=$trimmed
                resolve "$child" file
                read_list "$resolved"
                ;;
            +incdir+*)
                rest=${line#+incdir+}
                [[ -n $rest && $rest != *+ ]] || die "无效 incdir：$line"
                while [[ -n $rest ]]; do
                    directory=${rest%%+*}
                    resolve "$directory" dir
                    emit "+incdir+$resolved"
                    if [[ $rest == *+* ]]; then rest=${rest#*+}; else rest=; fi
                done
                ;;
            +define+*) emit "$line" ;;
            -v[[:space:]]*)
                trim "${line:2}"; resolve "$trimmed" file
                emit "-v $resolved"
                ;;
            -*|+*) die "不支持的条目（$path）：$line" ;;
            *.sv|*.v)
                resolve "$line" file
                emit "$resolved"
                ;;
            *) die "不支持的条目（$path）：$line" ;;
        esac
    done < "$path"
    unset 'active_files[${#active_files[@]}-1]'
}
read_list "$input"
[[ $count -gt 0 ]] || die '清单为空'
mv -f -- "$temporary" "$output"
echo "PASS：${output}（${count} 条，嵌套 -f 已展开）"
