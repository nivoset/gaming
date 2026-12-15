using UnityEngine;

namespace QuietLedger
{
    public sealed class MissionInteractable : MonoBehaviour
    {
        public enum Kind { Primary, Exit, Valve, Optional }
        private Kind kind;
        private string label;
        private bool used;
        public void Initialize(Kind type,string displayName){kind=type;label=displayName;}
        private void Update()
        {
            var game=GameDirector.Instance;
            if(game==null||game.CurrentScreen!=GameDirector.Screen.Playing)return;
            if(game.PlayerTransform!=null&&Vector3.Distance(transform.position,game.PlayerTransform.position)<3f)
                game.CurrentPrompt=Prompt(game);
        }
        private string Prompt(GameDirector game)
        {
            if(kind==Kind.Primary)return game.ObjectiveSecured?label+" secured":"E  •  Secure "+label;
            if(kind==Kind.Exit)return game.ObjectiveSecured?"E  •  Commit extraction":"Exit locked  •  secure the primary object first";
            if(kind==Kind.Valve)return used?"Valve already turned":"E  •  Turn irrigation valve";
            return used?"Ledger page collected":"E  •  Take optional ledger page";
        }
        public void Interact()
        {
            var game=GameDirector.Instance;if(game==null)return;
            if(Vector3.Distance(transform.position,game.PlayerTransform.position)>3f){game.CurrentPrompt="Move closer to interact.";return;}
            switch(kind)
            {
                case Kind.Primary:
                    if(!game.ObjectiveSecured){game.OnPrimarySecured();GetComponent<Renderer>().material.color=new Color(.35f,.8f,.56f);}else game.CurrentPrompt=label+" is already secured.";
                    break;
                case Kind.Exit:game.OnExtract();break;
                case Kind.Valve:if(!used){used=true;game.OnValve();GetComponent<Renderer>().material.color=new Color(.35f,.8f,.56f);}else game.CurrentPrompt="The valve is already set.";break;
                case Kind.Optional:if(!used){used=true;game.OnOptionalSecured(label);GetComponent<Renderer>().material.color=new Color(.35f,.8f,.56f);}else game.CurrentPrompt=label+" already collected.";break;
            }
        }
    }
}
