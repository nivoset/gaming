using UnityEngine;

namespace QuietLedger
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class PlayerMotor : MonoBehaviour
    {
        public float walkSpeed = 4.1f;
        public float crouchSpeed = 2.1f;
        public float lookSensitivity = 2.2f;
        private CharacterController controller;
        private Camera viewCamera;
        private float pitch, verticalVelocity, standingHeight = 1.8f;
        private GameDirector game;
        private float nextStep;

        private void Start()
        {
            controller=GetComponent<CharacterController>(); game=GameDirector.Instance;
            var eye=new GameObject("First-person view"); eye.transform.SetParent(transform,false); eye.transform.localPosition=new Vector3(0,.58f,0);
            viewCamera=eye.AddComponent<Camera>(); viewCamera.fieldOfView=76; viewCamera.nearClipPlane=.06f;
            gameObject.layer=2; eye.layer=0;
        }
        private void Update()
        {
            if(game==null||game.CurrentScreen!=GameDirector.Screen.Playing)return;
            if(Cursor.lockState==CursorLockMode.Locked)
            {
                transform.Rotate(Vector3.up,Input.GetAxis("Mouse X")*lookSensitivity,Space.World);
                pitch=Mathf.Clamp(pitch-Input.GetAxis("Mouse Y")*lookSensitivity,-82,82);
                viewCamera.transform.localRotation=Quaternion.Euler(pitch,0,0);
            }
            var crouch=Input.GetKey(KeyCode.LeftShift)||Input.GetKey(KeyCode.RightShift);
            game.IsCrouched=crouch;
            var targetHeight=crouch?1.05f:standingHeight;
            controller.height=Mathf.MoveTowards(controller.height,targetHeight,Time.deltaTime*4f);
            controller.center=new Vector3(0,controller.height*.5f,0);
            viewCamera.transform.localPosition=new Vector3(0,controller.height*.36f,0);
            var input=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical")); input=Vector2.ClampMagnitude(input,1);
            var speed=crouch?crouchSpeed:walkSpeed;
            if(game.IsWetWalkway&&new Vector2(transform.position.x,transform.position.z).magnitude<5.5f&&!crouch)speed*=.92f;
            var move=(transform.right*input.x+transform.forward*input.y)*speed;
            if(controller.isGrounded)verticalVelocity=-1.5f;else verticalVelocity-=20f*Time.deltaTime;
            controller.Move((move+Vector3.up*verticalVelocity)*Time.deltaTime);
            if(input.sqrMagnitude>.1f&&Time.time>nextStep)
            {
                nextStep=Time.time+(crouch?.65f:.42f);
                var loudness=crouch?.18f:(game.IsWetWalkway?1f:.6f);
                GuardAgent.HearFootstep(transform.position,loudness);
            }
            if(Input.GetKeyDown(KeyCode.E)) TryInteract();
        }
        private void TryInteract()
        {
            var ray=new Ray(viewCamera.transform.position,viewCamera.transform.forward);
            if(Physics.Raycast(ray,out var hit,2.7f,~(1<<2)))
            {
                var interactable=hit.collider.GetComponentInParent<MissionInteractable>();
                if(interactable!=null){interactable.Interact();return;}
                game.CurrentPrompt="That object is not usable.";return;
            }
            // Reachable prompt selection is also available without precise pixel aiming.
            var all=FindObjectsOfType<MissionInteractable>(); MissionInteractable nearest=null;var best=2.2f;
            foreach(var item in all){var d=Vector3.Distance(transform.position,item.transform.position);if(d<best){best=d;nearest=item;}}
            if(nearest!=null)nearest.Interact();else game.CurrentPrompt="Nothing usable is within reach.";
        }
        private void OnApplicationFocus(bool focused)
        {
            if(!focused&&game!=null) { Cursor.lockState=CursorLockMode.None; Cursor.visible=true; }
        }
    }
}
