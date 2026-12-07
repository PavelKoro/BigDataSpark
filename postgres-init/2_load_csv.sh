for f in /csv/*.csv; do
    echo "loading: $f"
    PGOPTIONS="-c datestyle=ISO,MDY" psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
        -c "\\copy mock_data FROM '$f' WITH (FORMAT csv, HEADER true)"
done
psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT count(*) AS mock_data_rows FROM mock_data"
