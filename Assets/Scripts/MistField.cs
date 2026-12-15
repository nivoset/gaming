using UnityEngine;

namespace QuietLedger
{
    public sealed class MistField : MonoBehaviour
    {
        private Renderer fieldRenderer;
        public void Initialize(bool active){fieldRenderer=GetComponent<Renderer>();SetActive(active);}
        public void SetActive(bool active){if(fieldRenderer==null)fieldRenderer=GetComponent<Renderer>();if(fieldRenderer!=null)fieldRenderer.enabled=active;}
    }
}
