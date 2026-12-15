using System.Collections.Generic;
using UnityEngine;

namespace QuietLedger
{
    /// <summary>
    /// Runtime-built vertical slice for The Quiet Ledger. All geometry uses Unity primitives;
    /// mission rules and colors are authored here so the trial runs without imported assets.
    /// </summary>
    public sealed class GameDirector : MonoBehaviour
    {
        public enum Screen { Menu, Briefing, Playing, Paused, Debrief }
        public enum Mission { Gallery, Conservatory }
        public static GameDirector Instance { get; private set; }

        public Screen CurrentScreen { get; private set; } = Screen.Menu;
        public Mission SelectedMission { get; private set; }
        public bool ObjectiveSecured { get; private set; }
        public bool ValveUsed { get; private set; }
        public bool SensorTriggered { get; private set; }
        public int Coins { get; private set; } = 3;
        public int SilkLines { get; private set; } = 1;
        public float MissionTime { get; private set; }
        public string PrimaryName => SelectedMission == Mission.Gallery ? "Glass Moth" : "Moon Orchid";
        public string MissionName => SelectedMission == Mission.Gallery ? "The Museum Gallery" : "The Conservatory";
        public Transform PlayerTransform { get; private set; }
        public bool IsMistActive { get; private set; }
        public bool IsWetWalkway { get; private set; }
        public bool IsCrouched { get; set; }
        public string CurrentPrompt { get; set; }
        public string NoticeSummary { get; private set; } = "No confirmed notice";
        public bool HadConfirmedNotice { get; private set; }

        private readonly List<string> eventsLog = new List<string>();
        private readonly List<GuardAgent> guards = new List<GuardAgent>();
        private readonly List<MistField> mistFields = new List<MistField>();
        private Transform worldRoot;
        private int selectedRoute;
        private Material floorMat, wallMat, trimMat, goldMat, coolMat, dangerMat, plantMat, mistMat;
        private Vector2 scroll;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void AutoStart()
        {
            if (FindObjectOfType<GameDirector>() != null) return;
            var root = new GameObject("Quiet Ledger — Runtime");
            root.AddComponent<GameDirector>();
        }

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            DontDestroyOnLoad(gameObject);
            MakePalette();
        }

        private void Update()
        {
            if (CurrentScreen == Screen.Playing) MissionTime += Time.deltaTime;
            if (Input.GetKeyDown(KeyCode.Escape))
            {
                if (CurrentScreen == Screen.Playing) { CurrentScreen = Screen.Paused; Cursor.lockState = CursorLockMode.None; Cursor.visible = true; }
                else if (CurrentScreen == Screen.Paused) Resume();
                else if (CurrentScreen == Screen.Menu || CurrentScreen == Screen.Briefing) { CurrentScreen = Screen.Menu; }
            }
            if (CurrentScreen == Screen.Playing && Input.GetKeyDown(KeyCode.Q)) ThrowCoin();
            if (CurrentScreen == Screen.Playing && Input.GetKeyDown(KeyCode.Tab)) { CurrentPrompt = "Inventory: " + Coins + " coins  •  " + SilkLines + " silk line"; }
        }

        private void MakePalette()
        {
            floorMat = Mat(new Color(.12f, .16f, .19f));
            wallMat = Mat(new Color(.28f, .32f, .34f));
            trimMat = Mat(new Color(.53f, .42f, .27f));
            goldMat = Mat(new Color(.88f, .67f, .30f), .15f);
            coolMat = Mat(new Color(.24f, .67f, .72f), .05f);
            dangerMat = Mat(new Color(.86f, .28f, .25f), .05f);
            plantMat = Mat(new Color(.27f, .50f, .34f));
            mistMat = Mat(new Color(.70f, .86f, .88f, .20f));
        }

        private static Material Mat(Color color, float metallic = 0f)
        {
            var shader = Shader.Find("Standard");
            var m = new Material(shader) { color = color };
            m.SetFloat("_Metallic", metallic);
            if (color.a < 1f) { m.SetFloat("_Mode", 3); m.SetInt("_SrcBlend", (int)UnityEngine.Rendering.BlendMode.SrcAlpha); m.SetInt("_DstBlend", (int)UnityEngine.Rendering.BlendMode.OneMinusSrcAlpha); m.SetInt("_ZWrite", 0); m.DisableKeyword("_ALPHATEST_ON"); m.EnableKeyword("_ALPHABLEND_ON"); m.DisableKeyword("_ALPHAPREMULTIPLY_ON"); m.renderQueue = 3000; }
            return m;
        }

        public void ChooseMission(Mission mission)
        {
            SelectedMission = mission;
            CurrentScreen = Screen.Briefing;
        }

        public void BeginMission(int route = 0)
        {
            ClearWorld();
            selectedRoute = route;
            ObjectiveSecured = false; ValveUsed = false; SensorTriggered = false; HadConfirmedNotice = false;
            NoticeSummary = "No confirmed notice"; Coins = 3; SilkLines = 1; MissionTime = 0; eventsLog.Clear();
            IsMistActive = SelectedMission == Mission.Conservatory;
            IsWetWalkway = false;
            CurrentScreen = Screen.Playing;
            worldRoot = new GameObject("Mission World").transform;
            BuildWorld(route);
            var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "Burglar"; player.transform.position = SelectedMission == Mission.Gallery ? new Vector3(route == 1 ? 0 : -11, 1, route == 1 ? 13 : -13) : new Vector3(route == 1 ? 0 : -12, 1, route == 1 ? 13 : -13);
            if (route == 1) player.transform.rotation = Quaternion.Euler(0, 180, 0);
            player.transform.localScale = new Vector3(.72f, 1f, .72f); player.GetComponent<Renderer>().material = Mat(new Color(.15f,.20f,.25f));
            player.GetComponent<Collider>().enabled = false;
            var character = player.AddComponent<CharacterController>(); character.height = 1.8f; character.radius = .36f; character.center = Vector3.zero;
            var motor = player.AddComponent<PlayerMotor>();
            PlayerTransform = player.transform;
            AddEvent("Attempt started: " + MissionName + (route == 1 ? " / alternate route" : " / perimeter route"));
            if (route == 1 && SelectedMission == Mission.Gallery) { SilkLines--; AddEvent("Silk line used to reach the skylight landing"); }
            Cursor.lockState = CursorLockMode.Locked; Cursor.visible = false;
            CurrentPrompt = "WASD move • Mouse look • E interact • Q coin • Shift crouch • Esc pause";
        }

        private void ClearWorld()
        {
            if (worldRoot != null) Destroy(worldRoot.gameObject);
            foreach (var go in FindObjectsOfType<PlayerMotor>()) Destroy(go.gameObject);
            guards.Clear(); mistFields.Clear(); PlayerTransform = null;
        }

        private void BuildWorld(int route)
        {
            var conservatory = SelectedMission == Mission.Conservatory;
            var accent = conservatory ? plantMat : trimMat;
            Block("Stone floor", new Vector3(0,-.35f,0), new Vector3(34,.7f,34), floorMat);
            // Mission room shell, with broad openings at each end to keep navigation legible.
            Block("North wall", new Vector3(0,2.2f,17), new Vector3(34,4.4f,.6f), wallMat);
            Block("South wall", new Vector3(0,2.2f,-17), new Vector3(34,4.4f,.6f), wallMat);
            Block("West wall", new Vector3(-17,2.2f,0), new Vector3(.6f,4.4f,34), wallMat);
            Block("East wall", new Vector3(17,2.2f,0), new Vector3(.6f,4.4f,34), wallMat);
            Block("Gallery divider west", new Vector3(-10,1.5f,7), new Vector3(14,3,.4f), wallMat);
            Block("Gallery divider east", new Vector3(10,1.5f,7), new Vector3(14,3,.4f), wallMat);
            for (int i=-2;i<=2;i++) Block("Ceiling beam", new Vector3(i*5,4.3f,0), new Vector3(.22f,.18f,33), accent);
            Light sun = new GameObject("Warm gallery light").AddComponent<Light>(); sun.transform.SetParent(worldRoot); sun.type=LightType.Directional; sun.transform.rotation=Quaternion.Euler(48,-28,0); sun.intensity=1.15f; sun.color=new Color(1f,.87f,.68f);
            RenderSettings.ambientLight = new Color(.36f,.40f,.42f);

            // Cover and display islands make line-of-sight readable and routes distinct.
            Block("Low plinth", new Vector3(-5,.55f,1), new Vector3(4,1.1f,1.1f), accent);
            Block("Tall display wall", new Vector3(5,1.65f,2.5f), new Vector3(.5f,3.3f,7), wallMat);
            Block("Crate cover", new Vector3(9,.65f,-4), new Vector3(2,1.3f,2), trimMat);
            Block("Service corridor", new Vector3(-11,1.4f,1), new Vector3(1.8f,2.8f,11), accent);
            if (conservatory)
            {
                for (int i=0;i<8;i++)
                {
                    var x = -13 + (i%4)*8.5f; var z = -7 + (i/4)*8f;
                    var pot = Block("Fern planter", new Vector3(x,.45f,z), new Vector3(2.1f,.9f,2.1f), accent);
                    var leaves = Block("Fern canopy", new Vector3(x,1.6f,z), new Vector3(2.3f,1.5f,2.3f), plantMat); leaves.GetComponent<Collider>().enabled=false;
                }
                var mist = Block("Irrigation mist", new Vector3(2,1.3f,0), new Vector3(7,2.6f,9), mistMat); mist.GetComponent<Collider>().isTrigger=true;
                var field = mist.AddComponent<MistField>(); field.Initialize(SelectedMission == Mission.Conservatory);
                mistFields.Add(field);
                var valve = Block("Irrigation valve", new Vector3(-8,.9f,4), new Vector3(.75f,1.8f,.75f), coolMat);
                valve.AddComponent<MissionInteractable>().Initialize(MissionInteractable.Kind.Valve, "Irrigation valve");
                Block("Wet walkway", new Vector3(1,.04f,0), new Vector3(5,.08f,11), coolMat);
            }
            else
            {
                // Pressure boundary around display: crossing is logged as a device event.
                var sensor = Block("Pressure-sensitive display field", new Vector3(1,.05f,0), new Vector3(5,.1f,5), dangerMat); sensor.GetComponent<Collider>().isTrigger=true;
                sensor.AddComponent<PressureSensor>();
                Block("Skylight landing", new Vector3(0,3.1f,11), new Vector3(4,.25f,3), coolMat);
                Block("Silk-line anchor", new Vector3(0,3.4f,13), new Vector3(.5f,.5f,.5f), goldMat);
            }

            var display = Block(conservatory ? "Orchid plinth" : "Glass Moth case", new Vector3(1,.65f,0), new Vector3(1.4f,1.3f,1.4f), goldMat);
            display.AddComponent<MissionInteractable>().Initialize(MissionInteractable.Kind.Primary, PrimaryName);
            var exit = Block("Extraction gate", new Vector3(0,1.3f,-15.7f), new Vector3(3.2f,2.6f,.5f), coolMat);
            exit.AddComponent<MissionInteractable>().Initialize(MissionInteractable.Kind.Exit, "Extraction gate");
            var optional = Block("Ledger page (optional)", new Vector3(-8,.5f,-3), new Vector3(.7f,1,.4f), trimMat);
            optional.AddComponent<MissionInteractable>().Initialize(MissionInteractable.Kind.Optional, "Ledger page");
            AddGuard("Gallery patrol", new Vector3(-2,1,-2), new Vector3[]{new Vector3(-2,1,-2),new Vector3(8,1,-2),new Vector3(8,1,5),new Vector3(-2,1,5)});
            AddGuard(conservatory ? "Conservator patrol" : "Night guard", new Vector3(10,1,10), new Vector3[]{new Vector3(10,1,10),new Vector3(-9,1,10),new Vector3(-9,1,-9),new Vector3(10,1,-9)});
            BuildWayfinding(conservatory, accent);
        }

        private void BuildWayfinding(bool conservatory, Material accent)
        {
            // Colored in-world landmarks; labels are repeated in briefing/HUD so color is never the only cue.
            Pillar("ENTRY", new Vector3(0,1.1f,-15), coolMat);
            Pillar(conservatory ? "DRY ROUTE" : "SERVICE", new Vector3(-12,1.1f,1), accent);
            Pillar(conservatory ? "MIST ROUTE" : "SKYLIGHT", new Vector3(0,1.1f,12), coolMat);
        }

        private void Pillar(string label, Vector3 pos, Material m)
        {
            var p=Block(label, pos, new Vector3(.35f,2.2f,.35f), m); p.GetComponent<Collider>().enabled=false;
        }

        private GameObject Block(string name, Vector3 pos, Vector3 scale, Material material)
        {
            var go=GameObject.CreatePrimitive(PrimitiveType.Cube); go.name=name; go.transform.SetParent(worldRoot); go.transform.position=pos; go.transform.localScale=scale; go.GetComponent<Renderer>().material=material; return go;
        }

        private void AddGuard(string label, Vector3 start, Vector3[] route)
        {
            var go=GameObject.CreatePrimitive(PrimitiveType.Capsule); go.name=label; go.transform.SetParent(worldRoot); go.transform.position=start; go.transform.localScale=new Vector3(.72f,1f,.72f); go.GetComponent<Renderer>().material=dangerMat;
            var agent=go.AddComponent<GuardAgent>(); agent.Initialize(this,route); guards.Add(agent);
        }

        public void AddEvent(string message)
        {
            var line = string.Format("{0:00}:{1:00}  {2}", (int)(MissionTime/60), (int)MissionTime%60, message);
            eventsLog.Add(line); if(eventsLog.Count>8) eventsLog.RemoveAt(0);
        }

        public void ConfirmNotice(string source, string stimulus)
        {
            HadConfirmedNotice=true; NoticeSummary=source+" / "+stimulus; AddEvent("Confirmed notice: "+NoticeSummary);
        }

        private void ThrowCoin()
        {
            if(Coins<=0){CurrentPrompt="No coins remaining."; return;}
            if(guards.Count==0){CurrentPrompt="No eligible listener nearby."; return;}
            GuardAgent closest=null; float best=14f;
            foreach(var g in guards){var d=Vector3.Distance(PlayerTransform.position,g.transform.position); if(d<best){best=d; closest=g;}}
            if(closest==null){CurrentPrompt="No guard can hear a coin here. Coin preserved."; return;}
            Coins--; AddEvent("Coin thrown; sound stimulus recorded"); closest.Investigate(PlayerTransform.position,"coin sound"); CurrentPrompt="Coin thrown. Nearest eligible listener investigates.";
        }

        public void OnPrimarySecured()
        {
            if(ObjectiveSecured)return; ObjectiveSecured=true; AddEvent(PrimaryName+" secured"); CurrentPrompt=PrimaryName+" secured. Reach the extraction gate.";
        }
        public void OnOptionalSecured(string item){AddEvent("Optional objective secured: "+item); CurrentPrompt=item+" secured (optional).";}
        public void OnSensor(){if(SensorTriggered)return; SensorTriggered=true; AddEvent("Pressure sensor registered a crossing"); CurrentPrompt="Pressure sensor registered the display boundary crossing.";}
        public void OnValve()
        {
            if(ValveUsed){CurrentPrompt="The valve is already set.";return;}
            ValveUsed=true; IsMistActive=true; IsWetWalkway=true; foreach(var m in mistFields)m.SetActive(true);
            AddEvent("Irrigation valve turned; mist pocket opened; walkway wet"); CurrentPrompt="Mist route open; wet walkway carries more sound risk.";
        }
        public void OnExtract()
        {
            if(!ObjectiveSecured){CurrentPrompt="Extraction blocked: secure the primary objective first."; AddEvent("Extraction attempted before objective secured"); return;}
            AddEvent("Extraction committed"); CurrentScreen=Screen.Debrief; Cursor.lockState=CursorLockMode.None; Cursor.visible=true;
        }
        public void Resume(){CurrentScreen=Screen.Playing; Cursor.lockState=CursorLockMode.Locked; Cursor.visible=false;}
        public void Restart(){BeginMission(selectedRoute);}
        public IReadOnlyList<string> Events => eventsLog;

        private void OnGUI()
        {
            GUI.skin.label.fontSize=15; GUI.skin.button.fontSize=17; GUI.skin.box.fontSize=16;
            if(CurrentScreen==Screen.Menu) DrawMenu();
            else if(CurrentScreen==Screen.Briefing) DrawBriefing();
            else if(CurrentScreen==Screen.Playing) DrawHUD();
            else if(CurrentScreen==Screen.Paused) DrawPause();
            else DrawDebrief();
        }
        private void DrawMenu()
        {
            BoxCenter("THE QUIET LEDGER\nA cat-burglar field trial", 460, 205, 360, 145);
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-170,UnityEngine.Screen.height/2+6,340,50),"Brief the Museum Gallery"))ChooseMission(Mission.Gallery);
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-170,UnityEngine.Screen.height/2+66,340,50),"Brief the Conservatory"))ChooseMission(Mission.Conservatory);
            GUI.Label(new Rect(UnityEngine.Screen.width/2-220,UnityEngine.Screen.height/2+130,440,40),"3D stealth sandbox • WASD + mouse • built from stock geometry");
        }
        private void DrawBriefing()
        {
            BoxCenter("JOB BRIEFING  /  "+MissionName, 560, 280, 460, 255);
            var mission=SelectedMission==Mission.Gallery;
            GUI.Label(new Rect(UnityEngine.Screen.width/2-205,UnityEngine.Screen.height/2-68,410,82), mission
                ? "Primary: recover the Glass Moth.\nExtract at the south gate. The display boundary has a pressure sensor."
                : "Primary: recover the Moon Orchid.\nExtract at the south gate. Mist reduces sight; wet ground carries sound.");
            GUI.Label(new Rect(UnityEngine.Screen.width/2-205,UnityEngine.Screen.height/2+10,410,54), mission
                ? "Choose a route. Service starts west. Skylight starts at the north landing and uses a silk line."
                : "Choose a route. Dry perimeter starts west. Mist route starts at the north landing.");
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-205,UnityEngine.Screen.height/2+80,195,48),mission?"Service route":"Dry perimeter"))BeginMission(0);
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2+10,UnityEngine.Screen.height/2+80,195,48),mission?"Skylight route":"Mist route"))BeginMission(1);
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-85,UnityEngine.Screen.height/2+137,170,40),"Back"))CurrentScreen=Screen.Menu;
        }
        private void DrawHUD()
        {
            GUI.Box(new Rect(16,14,370,116),"FIELD NOTES");
            GUI.Label(new Rect(30,42,345,80),MissionName+"\nPrimary: "+(ObjectiveSecured?"SECURED":"Recover the "+PrimaryName)+"\nTools: "+Coins+" coins  •  "+SilkLines+" silk line");
            GUI.Box(new Rect(UnityEngine.Screen.width-310,14,294,160),"STEALTH READOUT");
            GUI.Label(new Rect(UnityEngine.Screen.width-294,42,262,125),(HadConfirmedNotice?"NOTICE CONFIRMED":"No confirmed notice")+"\nSensor: "+(SensorTriggered?"triggered":"quiet")+"\nTime: "+(int)MissionTime+"s\n"+(IsWetWalkway?"Walkway wet • louder steps":"Walkway dry"));
            GUI.Box(new Rect(16,UnityEngine.Screen.height-160,370,144),"RECENT EVENTS");
            for(int i=0;i<eventsLog.Count;i++) GUI.Label(new Rect(28,UnityEngine.Screen.height-130+i*17,350,20),eventsLog[i]);
            GUI.Box(new Rect(UnityEngine.Screen.width/2-210,UnityEngine.Screen.height-64,420,38),string.IsNullOrEmpty(CurrentPrompt)?"WASD move  •  E interact  •  Q throw coin  •  Shift crouch  •  Esc pause":CurrentPrompt);
            GUI.Label(new Rect(UnityEngine.Screen.width-265,UnityEngine.Screen.height-55,250,25),"Tab inventory • Esc pause");
        }
        private void DrawPause()
        {
            BoxCenter("PAUSED",360,185,300,155);
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-125,UnityEngine.Screen.height/2+5,250,43),"Resume"))Resume();
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-125,UnityEngine.Screen.height/2+55,250,43),"Restart mission"))Restart();
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-125,UnityEngine.Screen.height/2+105,250,43),"Leave mission")){ClearWorld();CurrentScreen=Screen.Menu;}
        }
        private void DrawDebrief()
        {
            var ghost=ObjectiveSecured&&!HadConfirmedNotice&&!SensorTriggered;
            BoxCenter("JOB DEBRIEF",450,250,360,230);
            GUI.Label(new Rect(UnityEngine.Screen.width/2-160,UnityEngine.Screen.height/2-58,320,145),"Mission: "+MissionName+"\nPrimary objective: "+(ObjectiveSecured?"Complete":"Incomplete")+"\nNotice: "+(HadConfirmedNotice?NoticeSummary:"None recorded")+"\nPressure sensor: "+(SensorTriggered?"Triggered":"Quiet")+"\nRank: "+(ghost?"GHOST ELIGIBLE":"RECOVERY")+"\nTime: "+(int)MissionTime+" seconds");
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2-155,UnityEngine.Screen.height/2+80,145,42),"Replay"))Restart();
            if(GUI.Button(new Rect(UnityEngine.Screen.width/2+10,UnityEngine.Screen.height/2+80,145,42),"Mission board")){ClearWorld();CurrentScreen=Screen.Menu;}
        }
        private void BoxCenter(string title,float width,float height,float xoff,float yoff)
        {
            var x=UnityEngine.Screen.width/2-width/2;var y=UnityEngine.Screen.height/2-height/2;
            GUI.Box(new Rect(x,y,width,height),title);
        }
    }
}
