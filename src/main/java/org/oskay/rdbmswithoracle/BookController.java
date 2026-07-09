package org.oskay.rdbmswithoracle;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/books")
public class BookController {

    private final BookService bookService;

    public BookController(BookService bookService) {
        this.bookService = bookService;
    }


    @PostMapping("/import")
    public ResponseEntity<String> importBooks(@RequestBody String rawString) {
        try {
            bookService.importBooks(rawString);
            return ResponseEntity.ok("Books imported successfully via PL/SQL execution!");
        } catch (Exception e) {
            // PL/SQL katmanından fırlayan RAISE_APPLICATION_ERROR'ları yakalayıp 400 Bad Request basıyoruz
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body("Import process failed: " + e.getMessage());
        }
    }


    @GetMapping
    public ResponseEntity<List<BookDTO>> getAllBooks() {
        try {
            List<BookDTO> books = bookService.getAllBooks();
            return ResponseEntity.ok(books);
        } catch (Exception e) {
            // Sunucu veya veritabanı taraflı beklenmedik bir hatada HTTP 500 basıyoruz
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
}