package com.lessthanthree.dndapi.catalog;

import java.util.List;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/classes")
public class GameClassController {
    private final GameClassRepository repo;
    public GameClassController(GameClassRepository repo) { this.repo = repo; }

    @GetMapping
public List<ClassDto> all() {
    return repo.findAll()          // List<GameClass>, lo que sale de la BD
            .stream()              // la recorremos elemento a elemento
            .map(ClassDto::from)   // cada GameClass -> ClassDto
            .toList();             // la volvemos a juntar en una List<ClassDto>
}

   @GetMapping("/{id}")
public ClassDto byId(@PathVariable Integer id) {
    return repo.findById(id)            // Optional<GameClass>
            .map(ClassDto::from)        // Optional<ClassDto> (si estaba vacío, sigue vacío)
            .orElseThrow(() -> new ResponseStatusException(
                    HttpStatus.NOT_FOUND, "La clase con id " + id + " no existe"));
}
}