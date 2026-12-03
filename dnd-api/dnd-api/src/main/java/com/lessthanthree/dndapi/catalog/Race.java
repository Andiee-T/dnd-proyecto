package com.lessthanthree.dndapi.catalog;

import jakarta.persistence.*;

@Entity
@Table(name = "race")
public class Race {
    @Id
    private Integer id;
    private String name;
    @Column(name = "parent_id") private Integer parentId;
    @Column(name = "speed_ft") private Short speedFt;
    @Column(name = "darkvision_ft") private Short darkvisionFt;
    @Column(name = "source_book") private String sourceBook;

    public Integer getId() { return id; }
    public String getName() { return name; }
    public Integer getParentId() { return parentId; }
    public Short getSpeedFt() { return speedFt; }
    public Short getDarkvisionFt() { return darkvisionFt; }
    public String getSourceBook() { return sourceBook; }
}