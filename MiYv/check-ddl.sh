#!/usr/bin/env bash
# DDL 门禁：静态列引用 → 断裂自检 → 表名规范 → 基线执行 → 结构体检 → 反向自测（6库样本 + 1 无 BASELINE 标记样本）
# 用法： bash check-ddl.sh [schema.sql]
set -euo pipefail
SQL_FILE="${1:-schema.sql}"
DB=miyu
PASS=root
MYSQL_VERSION="${MYSQL_VERSION:-8.0.36}"
EXPECT_TABLES=27
BAD_DIR="${BAD_DDL_DIR:-tests/bad_ddl}"

BASELINE=$(mktemp); NEG=$(mktemp)
trap 'docker rm -f ddl-check >/dev/null 2>&1 || true; rm -f "$BASELINE" "$NEG"' EXIT

# 文件是三段结构：只执行第1段基线，第2段含 MyBatis 占位符不能灌库
awk '/-- >>> BASELINE/{flag=1;next}/-- <<< BASELINE END/{flag=0}flag' "$SQL_FILE" > "$BASELINE"
[ -s "$BASELINE" ] || { echo "FAIL: 未找到基线段标记"; exit 1; }

check_prefix() {
  local f="$1" names bad
  names=$(grep -oiE 'CREATE TABLE (IF NOT EXISTS )?`[^`]+`' "$f" | sed -E 's/.*`([^`]+)`/\1/' || true)
  [ -n "$names" ] || { echo "FAIL: 未解析到建表语句"; return 1; }
  bad=$(echo "$names" | grep -vE '^t_' || true)
  [ -z "$bad" ] || { echo "FAIL: 未使用 t_ 前缀"; echo "$bad"; return 1; }
  echo "$names" | wc -l | tr -d ' '
}

check_breaks() {
  local f="$1"
  if grep -nE 'DA TETIME|UPDA TE|CREA TE|VAR CHAR|BIG INT|DEC IMAL|TINY INT|VARB INARY|UPDA TECURRENT' "$f"; then
    echo "FAIL: 存在断裂或粘连关键字"; return 1
  fi
}

violations() {
  local db="$1"
  docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 -N -e "
SELECT CONCAT('缺created_time: ', t.table_name) FROM information_schema.tables t
 WHERE t.table_schema='$db' AND t.table_type='BASE TABLE'
   AND NOT EXISTS (SELECT 1 FROM information_schema.columns c
                    WHERE c.table_schema='$db' AND c.table_name=t.table_name
                      AND c.column_name='created_time');
SELECT CONCAT('缺updated_time: ', t.table_name) FROM information_schema.tables t
 WHERE t.table_schema='$db' AND t.table_type='BASE TABLE'
   AND t.table_name NOT IN ('t_chat_message','t_product_comment_like','t_drainage_record','t_notify_log')
   AND NOT EXISTS (SELECT 1 FROM information_schema.columns c
                    WHERE c.table_schema='$db' AND c.table_name=t.table_name
                      AND c.column_name='updated_time');
SELECT CONCAT('字符序不符: ', table_name) FROM information_schema.tables
 WHERE table_schema='$db' AND table_collation <> 'utf8mb4_0900_ai_ci';
SELECT CONCAT('非InnoDB: ', table_name, '=', engine) FROM information_schema.tables
 WHERE table_schema='$db' AND engine <> 'InnoDB';
SELECT CONCAT('无主键: ', t.table_name) FROM information_schema.tables t
 WHERE t.table_schema='$db'
   AND NOT EXISTS (SELECT 1 FROM information_schema.statistics s
                    WHERE s.table_schema='$db' AND s.table_name=t.table_name AND s.index_name='PRIMARY');
SELECT CONCAT('使用自增: ', table_name, '.', column_name) FROM information_schema.columns
 WHERE table_schema='$db' AND extra LIKE '%auto_increment%';
SELECT DISTINCT CONCAT('索引命名不规范: ', table_name, '.', index_name) FROM information_schema.statistics
 WHERE table_schema='$db' AND index_name <> 'PRIMARY' AND index_name NOT REGEXP '^(idx_|uk_)';
SELECT CONCAT('deleted类型错误: ', table_name, '=', data_type) FROM information_schema.columns
 WHERE table_schema='$db' AND column_name='deleted' AND data_type <> 'bigint';
SELECT CONCAT('时间精度不符: ', table_name, '.', column_name) FROM information_schema.columns
 WHERE table_schema='$db' AND data_type='datetime' AND datetime_precision <> 3;"
}

echo "== 0) 静态列引用校验（sqlglot，CI 镜像已预装依赖，缺失即 FAIL）=="
if python3 -c 'import sqlglot' 2>/dev/null; then
  python3 tools/verify_sql.py "$SQL_FILE"
else
  echo "FAIL: 缺 sqlglot，请执行 pip install sqlglot（sqlglot 由 CI 镜像预装，本机可跳过安装但不得跳过本步）"; exit 1
fi

echo "== 1) 关键字断裂自检 =="
check_breaks "$BASELINE"; echo OK

echo "== 2) 表名规范与数量 =="
CNT_SQL=$(check_prefix "$BASELINE")
CNT_FILE=$(grep -oE 'CREATE TABLE ' "$SQL_FILE" | wc -l | tr -d ' ')
[ "$CNT_SQL" = "$CNT_FILE" ] || { echo "FAIL: 基线 $CNT_SQL 张 ≠ 全文件 $CNT_FILE 张，检查标记"; exit 1; }
[ "$CNT_SQL" -eq "$EXPECT_TABLES" ] || { echo "FAIL: 表数 $CNT_SQL ≠ 文档声明 $EXPECT_TABLES，改表必须同步文档与断言"; exit 1; }
echo "OK：$CNT_SQL 张表"

echo "== 3) 基线执行（MySQL ${MYSQL_VERSION}，TCP 就绪后再灌）=="
docker rm -f ddl-check >/dev/null 2>&1 || true
docker run -d --name ddl-check -e MYSQL_ROOT_PASSWORD="$PASS" \
  -e MYSQL_DATABASE="$DB" "mysql:${MYSQL_VERSION}" >/dev/null
READY=0
for i in $(seq 1 90); do
  if docker exec ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 -P3306 -N -e "SELECT 1" >/dev/null 2>&1; then READY=1; break; fi
  sleep 2
done
[ "$READY" = "1" ] || { echo "FAIL: MySQL 启动超时或未监听 TCP"; exit 1; }
docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 "$DB" < "$BASELINE"
echo "OK: 基线可执行"

echo "== 4) 结构规范体检 =="
violations "$DB" > "$NEG"
if [ -s "$NEG" ]; then echo "FAIL:"; cat "$NEG"; exit 1; fi
echo "OK: 无违规项"

echo "== 5) 反向自测：6 个数据库样本 + 1 个无 BASELINE 标记样本 =="
[ -d "$BAD_DIR" ] || { echo "FAIL: 缺少 $BAD_DIR"; exit 1; }
N=0
for f in "$BAD_DIR"/*.sql; do
  case "$f" in *06_no_baseline_marker*) continue;; esac
  N=$((N+1)); bdb="miyu_bad_$N"; base=$(basename "$f")
  docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 -e "DROP DATABASE IF EXISTS $bdb; CREATE DATABASE $bdb;" >/dev/null
  if ! docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 "$bdb" < "$f" 2>/tmp/neg_err_$$.txt; then
    case "$base" in
      05_dup_table*) grep -q 'ERROR 1050' /tmp/neg_err_$$.txt \
          && echo "OK: $base 被 ERROR 1050（表重复）拦截" \
          || { echo "FAIL: $base 失败原因不是重复表"; sed 's/^/    /' /tmp/neg_err_$$.txt; exit 1; };;
      *) echo "FAIL: $base 出现非预期执行错误"; sed 's/^/    /' /tmp/neg_err_$$.txt; exit 1;;
    esac
    rm -f /tmp/neg_err_$$.txt
    docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 -e "DROP DATABASE $bdb;" >/dev/null
    continue
  fi
  rm -f /tmp/neg_err_$$.txt
  : > "$NEG"
  check_breaks "$f" >> "$NEG" 2>&1 || true
  case "$base" in
    02_bad_prefix*) check_prefix "$f" > /tmp/neg_p_$$.txt 2>&1 || echo "未使用 t_ 前缀" >> "$NEG"; rm -f /tmp/neg_p_$$.txt;;
    *) violations "$bdb" >> "$NEG";;
  esac
  if [ -s "$NEG" ]; then
    echo "OK: $base 被拦截 → $(head -1 "$NEG" | cut -c1-60)"
  else
    echo "FAIL: $base 未被拦截（门禁本身失效）"; exit 1
  fi
  docker exec -i ddl-check mysql -uroot -p"$PASS" -h127.0.0.1 -e "DROP DATABASE $bdb;" >/dev/null
done
[ "$N" -eq 6 ] || { echo "FAIL: 数据库类反向样本数 $N ≠ 6"; exit 1; }

# 06 覆盖第0步抽段逻辑：无标记 → 基线为空 → 必须 FAIL
MARK=$(mktemp)
awk '/-- >>> BASELINE/{flag=1;next}/-- <<< BASELINE END/{flag=0}flag' "$BAD_DIR/06_no_baseline_marker.sql" > "$MARK"
if [ -s "$MARK" ]; then echo "FAIL: 无标记样本仍抽出内容，分段逻辑失效"; rm -f "$MARK"; exit 1; fi
rm -f "$MARK"
echo "OK: 06_no_baseline_marker 被抽段逻辑拦截（基线为空）"

echo "== 6) V1 基线与 schema.sql 第1段等价性 =="
V1=db/migration/V1__baseline.sql
norm() { grep -v '^[[:space:]]*--' "$1" | sed -E 's/[[:space:]]+/ /g;s/^ //;s/ $//' | grep -v '^$'; }
if [ -f "$V1" ]; then
  if ! diff <(norm "$BASELINE") <(norm "$V1") > "$NEG"; then
    echo "FAIL: schema.sql 基线段与 V1__baseline.sql 不一致（两份真相）"; head -30 "$NEG"; exit 1
  fi
  echo "OK: V1 与基线逐字等价"
else
  echo "FAIL: 缺少 $V1；上线前必须补齐，且 CI 必须能校验"; exit 1
fi

echo "== 全部通过：$CNT_SQL 张表、基线可执行、7 个样本全部拦截、V1 等价 =="
#（注：内容由AI生成）