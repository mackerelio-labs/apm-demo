case "$MYSQL_MONITOR_PASSWORD" in
  ''|*[!0-9a-f]*)
    echo "MYSQL_MONITOR_PASSWORD must contain only lowercase hexadecimal characters" >&2
    exit 1
    ;;
esac

MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot <<SQL
CREATE DATABASE IF NOT EXISTS sample_test;
GRANT ALL PRIVILEGES ON sample_test.* TO 'app'@'%';
CREATE USER 'monitor'@'%' IDENTIFIED BY '$MYSQL_MONITOR_PASSWORD';
GRANT PROCESS, REPLICATION CLIENT ON *.* TO 'monitor'@'%';
GRANT SELECT ON performance_schema.* TO 'monitor'@'%';
SQL
