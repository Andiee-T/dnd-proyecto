package com.lessthanthree.dndapi.catalog;

import jakarta.persistence.*;

@Entity
@Table(name = "ability")
public class Ability {
    @Id
    private Integer id;
    private String code;
    private String name;

    public Integer getId() { return id; }
    public String getCode() { return code; }
    public String getName() { return name; }
}