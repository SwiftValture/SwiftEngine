package shaderslmfao;

import flixel.system.FlxAssets.FlxShader;

class PixelPerfectShader extends FlxShader
{
	@:glFragmentSource('
    	#pragma header
    
        uniform float pixelZoom;
    
        void main() {
        	vec2 camPos = getCamPos(openfl_TextureCoordv);
    
        	camPos = vec2(0.5, 0.5) + ((camPos - vec2(0.5, 0.5)) * pixelZoom);
    
        	gl_FragColor = textureCam(bitmap, camPos);
        } //doesnt work at all :) 
')
	public function new()
	{
		super();
	}
}
