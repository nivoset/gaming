import subprocess,pathlib,base64
P=pathlib.Path
subprocess.run(['python','sim.py'],check=True)
subprocess.run(['node_modules/.bin/esbuild','main.js','--bundle','--minify','--outfile=bundle.js'],check=True)
P('preview/index.html').write_text(P('preview/index.src').read_text().replace('PICTURE',base64.b64encode(P('Unity/Assets/Resources/Sunset.png').read_bytes()).decode()).replace('SIMULATION',P('simulation.js').read_text()).replace('RENDERER',P('bundle.js').read_text().replace('</script','<\\/script')))
