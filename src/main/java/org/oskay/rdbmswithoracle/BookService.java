package org.oskay.rdbmswithoracle;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;
import org.springframework.stereotype.Service;

import java.sql.ResultSet;
import java.util.List;
import java.util.Map;

@Service
public class BookService {

    private final JdbcTemplate jdbcTemplate;

    public BookService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public void importBooks(String rawString) {
        // En güvenli yöntem: Doğrudan PL/SQL bloğu olarak soru işaretiyle çağırıyoruz
        jdbcTemplate.update(
                "BEGIN BOOK_OPERATIONS.IMPORT_BOOKS_DIRECT(?); END;",
                rawString
        );
    }

    @SuppressWarnings("unchecked")
    public List<BookDTO> getAllBooks() {
        SimpleJdbcCall fetchCall = new SimpleJdbcCall(jdbcTemplate)
                .withCatalogName("BOOK_OPERATIONS")
                .withProcedureName("FETCH_ALL_BOOKS")
                .returningResultSet("p_cursor", (ResultSet rs, int rowNum) -> new BookDTO(
                        rs.getLong("id"),
                        rs.getString("title"),
                        rs.getString("author_name"),
                        rs.getString("publisher_name")
                ));

        Map<String, Object> result = fetchCall.execute();
        return (List<BookDTO>) result.get("p_cursor");
    }
}