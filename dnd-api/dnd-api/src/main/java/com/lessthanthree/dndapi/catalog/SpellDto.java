package com.lessthanthree.dndapi.catalog;

public record SpellDto(Integer id, String name, Integer level, String school,
                       boolean concentration, boolean ritual) {

    // Convierte la entidad en el DTO
    public static SpellDto from(Spell s) {
        return new SpellDto(
                s.getId(),
                s.getName(),
                s.getLevel(),
                s.getSchool().getName(),   // tenemos que saber a que escuela pertenece cada hechizo
                s.isConcentration(),
                s.isRitual());
    }
}