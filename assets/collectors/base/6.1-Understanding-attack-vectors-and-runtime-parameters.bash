#!/usr/bin/env bash
read -r -d '' SQL <<EOF
SELECT name,setting,context,source FROM pg_settings WHERE
  (name = 'archive_command' AND setting != 'envdir "/run/etc/wal-e.d/env" wal-g wal-push "%p"') OR 
  (name = 'archive_mode' AND setting != 'on') OR 
  (name = 'archive_timeout' AND setting != '1800') OR 
  (name = 'autovacuum_analyze_scale_factor' AND setting != '0.02') OR 
  (name = 'autovacuum_max_workers' AND setting != '5') OR 
  (name = 'autovacuum_vacuum_scale_factor' AND setting != '0.05') OR 
  (name = 'checkpoint_completion_target' AND setting != '0.9') OR 
  (name = 'DateStyle' AND setting != 'ISO, MDY') OR 
  (name = 'default_text_search_config' AND setting != 'pg_catalog.english') OR 
  (name = 'dynamic_shared_memory_type' AND setting != 'posix') OR 
  (name = 'extwlist.custom_path' AND setting != '/scripts') OR 
  (name = 'extwlist.extensions' AND setting != 'btree_gin,btree_gist,citext,extra_window_functions,first_last_agg,hll,hstore,hypopg,intarray,ltree,pgcrypto,pgq,pgq_node,pg_trgm,postgres_fdw,roaringbitmap,tablefunc,uuid-ossp,vector,timescaledb,pg_partman') OR 
  (name = 'hot_standby' AND setting != 'on') OR 
  (name = 'lc_messages' AND setting != 'en_US.utf-8') OR 
  (name = 'lc_monetary' AND setting != 'en_US.utf-8') OR 
  (name = 'lc_numeric' AND setting != 'en_US.utf-8') OR 
  (name = 'lc_time' AND setting != 'en_US.utf-8') OR 
  (name = 'listen_addresses' AND setting != '*') OR 
  (name = 'log_autovacuum_min_duration' AND setting != '0') OR 
  (name = 'log_checkpoints' AND setting != 'on') OR 
  (name = 'log_connections' AND setting != 'on') OR 
  (name = 'log_destination' AND setting != 'csvlog') OR 
  (name = 'log_directory' AND setting != '../pg_log') OR 
  (name = 'log_disconnections' AND setting != 'on') OR 
  (name = 'log_error_verbosity' AND setting != 'verbose') OR 
  (name = 'log_file_mode' AND setting != '0600') OR 
  (name = 'log_filename' AND setting != 'postgresql-%u.log') OR 
  (name = 'logging_collector' AND setting != 'on') OR 
  (name = 'log_line_prefix' AND setting != '%m [%p]: [%l-1] db=%d,user=%u,app=%a,client=%h ') OR 
  (name = 'log_lock_waits' AND setting != 'on') OR 
  (name = 'log_min_duration_statement' AND setting != '500') OR 
  (name = 'log_min_error_statement' AND setting != 'warning') OR 
  (name = 'log_rotation_age' AND setting != '1440') OR 
  (name = 'log_statement' AND setting != 'none') OR 
  (name = 'log_temp_files' AND setting != '0') OR 
  (name = 'log_timezone' AND setting != 'Etc/UTC') OR 
  (name = 'log_truncate_on_rotation' AND setting != 'on') OR 
  (name = 'max_connections' AND setting != '100') OR 
  (name = 'max_locks_per_transaction' AND setting != '64') OR 
  (name = 'max_prepared_transactions' AND setting != '0') OR 
  (name = 'max_replication_slots' AND setting != '10') OR 
  (name = 'max_slot_wal_keep_size' AND setting != '1024') OR 
  (name = 'max_wal_senders' AND setting != '10') OR 
  (name = 'max_wal_size' AND setting != '1024') OR 
  (name = 'max_worker_processes' AND setting != '8') OR 
  (name = 'min_wal_size' AND setting != '80') OR 
  (name = 'password_encryption' AND setting != 'scram-sha-256') OR 
  (name = 'pgaudit.log' AND setting != 'ddl,role') OR 
  (name = 'pgaudit.log_catalog' AND setting != 'off') OR 
  (name = 'pgaudit.log_parameter' AND setting != 'on') OR 
  (name = 'pgaudit.log_relation' AND setting != 'on') OR 
  (name = 'pg_stat_statements.max' AND setting != '500') OR 
  (name = 'pg_stat_statements.track_utility' AND setting != 'off') OR 
  (name = 'port' AND setting != '5432') OR 
  (name = 'shared_buffers' AND setting != '8192') OR 
  (name = 'shared_preload_libraries' AND setting != 'pg_stat_statements,pgextwlist,pg_auth_mon,set_user,timescaledb,pg_cron,pg_stat_kcache,pgaudit') OR 
  (name = 'ssl' AND setting != 'on') OR 
  (name = 'ssl_cert_file' AND setting != '/tls/tls.crt') OR 
  (name = 'ssl_ciphers' AND setting != 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384') OR 
  (name = 'ssl_key_file' AND setting != '/tls/tls.key') OR 
  (name = 'ssl_min_protocol_version' AND setting != 'TLSv1.2') OR 
  (name = 'ssl_prefer_server_ciphers' AND setting != 'on') OR 
  (name = 'tcp_keepalives_idle' AND setting != '0') OR 
  (name = 'tcp_keepalives_interval' AND setting != '0') OR 
  (name = 'TimeZone' AND setting != 'Etc/UTC') OR 
  (name = 'track_commit_timestamp' AND setting != 'off') OR 
  (name = 'track_functions' AND setting != 'all') OR 
  (name = 'wal_compression' AND setting != 'pglz') OR 
  (name = 'wal_keep_size' AND setting != '1024') OR 
  (name = 'wal_level' AND setting != 'replica') OR 
  (name = 'wal_log_hints' AND setting != 'on');
EOF
res=$(sqlexec "$SQL")
if test -n "$res"; then
  fail "Some settings are not at their approved values: $res"
fi

echo "All settings are not at their approved values"
