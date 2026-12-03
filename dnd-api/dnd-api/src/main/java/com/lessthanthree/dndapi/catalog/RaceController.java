package com.lessthanthree.dndapi.catalog;

import java.util.List;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/races")
public class RaceController {
    private final RaceRepository repo;
    public RaceController(RaceRepository repo) { this.repo = repo; }

    @GetMapping
    public List<Race> all() { return repo.findAll(); }

    @GetMapping("/{id}")
    public Race byId(@PathVariable Integer id) {
        return repo.findById(id)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "La raza con id " + id + " no existe"));
    }
}