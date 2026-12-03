package com.lessthanthree.dndapi.character;

public record CharacterDto(Integer id, String name, Integer level, boolean alive,
                           String race, String className, String subclass, String background) {

    public static CharacterDto from(CharacterSummary c) {
        return new CharacterDto(
                c.getCharacterId(),
                c.getCharacterName(),
                c.getLevel(),
                c.isAlive(),
                c.getRace(),
                c.getClassName(),
                c.getSubclass(),
                c.getBackground());
    }
}