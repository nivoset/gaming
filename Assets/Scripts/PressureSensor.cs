using UnityEngine;

namespace QuietLedger
{
    public sealed class PressureSensor : MonoBehaviour
    {
        private void OnTriggerEnter(Collider other)
        {
            if(other.GetComponent<PlayerMotor>()!=null)GameDirector.Instance?.OnSensor();
        }
    }
}
