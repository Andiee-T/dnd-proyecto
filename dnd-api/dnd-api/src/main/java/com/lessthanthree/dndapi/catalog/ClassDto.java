package com.lessthanthree.dndapi.catalog;

public record ClassDto(Integer id, String name, Integer hitDie, String caster,
                       String primaryAbility, String spellAbility) {

    // Convierte la entidad en el DTO
    public static ClassDto from(GameClass c) {
        return new ClassDto(
                c.getId(),
                c.getName(),
                c.getHitDie(),
                c.getCaster(),
                c.getPrimaryAbility().getCode(),
                c.getSpellAbility() == null ? null : c.getSpellAbility().getCode());
    }
}