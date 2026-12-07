FROM apache/spark:3.5.3

ADD --chmod=644 https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.4/postgresql-42.7.4.jar /opt/spark/jars/
ADD --chmod=644 https://repo1.maven.org/maven2/com/clickhouse/clickhouse-jdbc/0.7.1/clickhouse-jdbc-0.7.1-all.jar /opt/spark/jars/

ENV PATH="/opt/spark/bin:${PATH}"
