package com.lessthanthree.dndapi.catalog;

import jakarta.persistence.*;

@Entity
@Table(name = "magic_school")
public class MagicSchool {
    @Id
    private Integer id;
    private String name;

    public Integer getId() { return id; }
    public String getName() { return name; }
}