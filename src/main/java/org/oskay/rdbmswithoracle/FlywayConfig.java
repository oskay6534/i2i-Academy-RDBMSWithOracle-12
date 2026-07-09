package org.oskay.rdbmswithoracle;

import org.flywaydb.core.Flyway;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class FlywayConfig {

    @Bean(initMethod = "migrate")
    public Flyway flyway() {
        return Flyway.configure()
                .dataSource("jdbc:oracle:thin:@localhost:1521/XEPDB1", "academy_user", "academy_password")
                .locations("classpath:db/migration")
                .baselineOnMigrate(true)
                .load();
    }
}