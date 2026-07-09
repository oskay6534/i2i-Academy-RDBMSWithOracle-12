package org.oskay.rdbmswithoracle;

public class BookDTO {
    private Long id;
    private String title;
    private String authorName;
    private String publisherName;


    public BookDTO(Long id, String title, String authorName, String publisherName) {
        this.id = id;
        this.title = title;
        this.authorName = authorName;
        this.publisherName = publisherName;
    }

    public Long getId() { return id; }
    public String getTitle() { return title; }
    public String getAuthorName() { return authorName; }
    public String getPublisherName() { return publisherName; }
}