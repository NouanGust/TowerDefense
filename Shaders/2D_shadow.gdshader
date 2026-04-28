shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.5);
uniform float height : hint_range(0.0, 2.0) = 0.5;
uniform float skew : hint_range(-2.0, 2.0) = 0.5;
uniform vec2 offset = vec2(0.0, 0.0);

void fragment() {
    // Cor original do sprite
    vec4 main_texture = texture(TEXTURE, UV);

    // Cálculo da deformação da sombra
    vec2 shadow_uv = UV;
    shadow_uv.y = (shadow_uv.y - 1.0) / height + 1.0;
    shadow_uv.x -= (UV.y - 1.0) * skew;
    shadow_uv += offset * TEXTURE_PIXEL_SIZE;

    // Amostragem da textura para a sombra
    vec4 shadow_texture = texture(TEXTURE, shadow_uv);

    // Define a cor da sombra baseada no alpha da textura original
    // Mas apenas onde a sombra "projetada" existe
    vec4 final_shadow = vec4(shadow_color.rgb, shadow_texture.a * shadow_color.a);

    // Se o pixel for da sombra (fora da área do sprite original) ou sprite original
    // Aqui fazemos o "mix" simples: se o sprite original for transparente, mostra a sombra
    if (main_texture.a > 0.0) {
        COLOR = main_texture;
    } else {
        COLOR = final_shadow;
    }
}