# (12/2026) Lanzador experto y otras dos dotes del modulo que la mezcla habia ocultado (cambiaron de nombre en PRC8),
# mas las clases habilitadas que PRC8 suma.
_ACTIVAS=(3121,3122,3123,3124,3125,4151,4313,24086,24087,24088,24089,24090,24094,24098,24099,24101,24259)
for _f in _ACTIVAS:
    FT.rows[_f]['allclassescanuse']='1'
_LE={3121:'bardo',3122:'clérigo',3123:'druida',3124:'hechicero',3125:'mago',24086:'paladín',24087:'explorador',24088:'asesino',24089:'guardia negro',24090:'adepto ocular',24094:'caballero del Cáliz',24098:'soldado de la luz',24099:'señor de las sombras de Telflammar',24101:'caballero del Círculo medio',24259:'agente arpista'}
# todas comparten el mismo strref de descripcion: el texto no puede nombrar una clase
for _f,_c in _LE.items():
    _par(_f,'Lanzador experto (%s)'%_c,'Tipo de dote: general\nRequisitos: Conocimiento de conjuros 4.\n\nBeneficio: tu nivel de lanzador de la clase que indica la dote aumenta hasta en 4, sin superar tu nivel de personaje.')
_txt(int(FT.rows[3312]['feat'])-B0,'Lanzador experto (caballero del Tejido)')
