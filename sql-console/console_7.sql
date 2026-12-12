DROP TABLE comments;

SHOW max_connections;

SELECT
    pid,
    usename,
    application_name,
    client_addr,
    state,
    query_start,
    LEFT(query, 80) as current_query
FROM pg_stat_activity
WHERE datname = 'ecommerce_db'
ORDER BY state, query_start DESC;

SELECT state, COUNT(*) as total_connections
FROM pg_stat_activity
GROUP BY state ;