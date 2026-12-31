-- rename it to description.lua
livery = 
{
    {"pilotmat", ROUGHNESS_METALLIC, "A29_FAB_Macacao_RoughMet", true};
    {"A29_Rosto", ROUGHNESS_METALLIC, "A29_FAB_Rosto_RoughMet", true};
    {"A29_Colete", ROUGHNESS_METALLIC, "A29_FAB_Colete_RoughMet", true};
    {"A29_HGU", ROUGHNESS_METALLIC, "A29_FAB_HGU_RoughMet", true};
    {"a29b_01.bmp", 0, "a29b_01", false};
    {"a29b_01.bmp", ROUGHNESS_METALLIC, "a29b_01_90MIL_RoughMet", false};
	{"A-29B Pilot.dds",	DIFFUSE			,	"a29b_pilot", false};
    {"a29b_mirror", 0, "mirrors", true}; -- dynamic mirror replacement texture	

}
custom_args = { [1471] = 1.0 } -- shows the Brazilian Air Force patches on the pilots
