package com.lessthanthree.dndapi.character;

import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.data.web.PagedModel;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/characters")
public class CharacterController {
    private final CharacterSummaryRepository repo;
    public CharacterController(CharacterSummaryRepository repo) { this.repo = repo; }

    @GetMapping
    public PagedModel<CharacterDto> list(@PageableDefault(size = 20, sort = "characterId") Pageable pageable) {
        return new PagedModel<>(repo.findAll(pageable).map(CharacterDto::from));
    }
}