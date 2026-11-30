shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform float u_d_phi_dt : hint_range(0.0, 10.0) = 1.0;
uniform float u_epistemic_tension : hint_range(0.0, 1.0) = 0.2;
uniform float u_harmonic_scar_count = 0.0;

uniform vec4 u_gold_emission_color : source_color = vec4(1.0, 0.75, 0.2, 1.0);

void fragment() {
    ALBEDO = vec3(0.06, 0.07, 0.09);
    ROUGHNESS = 0.25;
    METALLIC = 0.9;

    float pulse = sin(TIME * 2.0 * u_d_phi_dt) * 0.5 + 0.5;
    float total_emission_gain = (u_epistemic_tension * 3.0) + (u_harmonic_scar_count * 1.5) + (pulse * u_d_phi_dt);

    EMISSION = u_gold_emission_color.rgb * total_emission_gain;
}
