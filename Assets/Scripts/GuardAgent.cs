using UnityEngine;

namespace QuietLedger
{
    public sealed class GuardAgent : MonoBehaviour
    {
        private GameDirector game;
        private Vector3[] route;
        private int waypoint;
        private float suspicion, investigationTimer, noticeCooldown;
        private Vector3 investigationPoint;
        private string investigationStimulus;
        private bool investigating;
        private float speed=1.65f;

        public void Initialize(GameDirector owner, Vector3[] patrol)
        {
            game=owner;route=patrol;waypoint=0;
        }
        private void Update()
        {
            if(game==null||game.CurrentScreen!=GameDirector.Screen.Playing||game.PlayerTransform==null)return;
            var p=game.PlayerTransform.position;
            if(investigating)
            {
                MoveToward(investigationPoint,speed*1.25f);
                if(Vector3.Distance(transform.position,investigationPoint)<.65f)investigationTimer-=Time.deltaTime;
                if(investigationTimer<=0){investigating=false;game.AddEvent(name+" resumed patrol");}
            }
            else if(route!=null&&route.Length>0)
            {
                MoveToward(route[waypoint],speed);
                if(Vector3.Distance(transform.position,route[waypoint])<.5f)waypoint=(waypoint+1)%route.Length;
            }
            noticeCooldown=Mathf.Max(0,noticeCooldown-Time.deltaTime);
            var delta=p-transform.position;var dist=delta.magnitude;
            var inMist=game.IsMistActive&&dist<9f&&Mathf.Abs(p.x)<6f&&p.z>-5&&p.z<6;
            var range=inMist?5f:(game.IsCrouched?8f:12f);
            var facing=Vector3.Dot(transform.forward,delta.normalized)>.05f || dist<3f;
            var clear=!Physics.Linecast(transform.position+Vector3.up*.7f,p+Vector3.up*.2f,out var hit) || hit.transform==game.PlayerTransform;
            var exposed=dist<range&&facing&&clear&&!game.IsCrouched;
            if(dist<range&&facing&&clear)
            {
                suspicion+=Time.deltaTime*(exposed?17f:7f);
                if(suspicion>100f&&noticeCooldown<=0)
                {
                    noticeCooldown=10f;suspicion=100f;game.ConfirmNotice(name,"player observed in the open");
                }
            }
            else suspicion=Mathf.Max(0,suspicion-Time.deltaTime*9f);
            var renderer=GetComponent<Renderer>();
            if(renderer!=null)renderer.material.color=suspicion>65?new Color(.95f,.24f,.2f):suspicion>20?new Color(.94f,.62f,.22f):new Color(.65f,.30f,.27f);
        }
        private void MoveToward(Vector3 target,float moveSpeed)
        {
            var d=target-transform.position; d.y=0;
            if(d.sqrMagnitude>.01f){transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(d),Time.deltaTime*5f);transform.position+=d.normalized*moveSpeed*Time.deltaTime;}
        }
        public void Investigate(Vector3 position,string stimulus)
        {
            if(investigating&&investigationStimulus=="coin sound")return;
            investigating=true;investigationPoint=position;investigationStimulus=stimulus;investigationTimer=5f;
            if(game!=null)game.AddEvent(name+" investigating "+stimulus);
        }
        public static void HearFootstep(Vector3 position,float loudness)
        {
            if(loudness<.35f)return;
            var all=FindObjectsOfType<GuardAgent>();GuardAgent nearest=null;float best=7f*loudness;
            foreach(var g in all){var d=Vector3.Distance(g.transform.position,position);if(d<best){best=d;nearest=g;}}
            if(nearest!=null)nearest.Investigate(position,"footsteps");
        }
    }
}
