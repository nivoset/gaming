import re
s=open('Unity/Assets/Delivery.cs').read()
fields=re.findall(r'public (?:double|bool|int) ([\w,]+);',s)
s=re.sub(r'public (?:double|bool|int) ([\w,]+);',lambda a:';'.join('this.'+k+'=0' for k in a.group(1).split(','))+';',s)
s=s[s.index('{')+1:s.rindex('}')]
s=s.replace('public Delivery(){Reset();}','Reset();')
s=re.sub(r'public (?:bool|int|void|double) (\w+)\((.*?)\)',lambda a:'function '+a[1]+'('+re.sub(r'(double|bool|int) ','',a[2])+')',s)
s=re.sub(r'\b(bool|int|double) ', 'let ',s)
for n in ['Sqrt','Abs','Min','Max','Atan2','Exp']:s=s.replace('Math.'+n,'Math.'+n.lower())
s=s.replace('?.','? .')
open('simulation.js','w').write("function Delivery(){ with(this){"+s+"this.Tick=Tick;this.Zone=Zone;this.Reset=Reset;this.Floor=Floor;}}")
