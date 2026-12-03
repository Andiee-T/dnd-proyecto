package com.lessthanthree.dndapi.catalog;

import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/spells")
public class SpellController {
    private final SpellRepository repo;
    public SpellController(SpellRepository repo) { this.repo = repo; }

    @GetMapping
    public List<SpellDto> search(@RequestParam(required = false) Integer level,
                                 @RequestParam(required = false) String school) {
        return repo.findAll().stream()
                .filter(s -> level == null || s.getLevel().equals(level))
                .filter(s -> school == null || s.getSchool().getName().equalsIgnoreCase(school))
                .map(SpellDto::from)
                .toList();
    }
}