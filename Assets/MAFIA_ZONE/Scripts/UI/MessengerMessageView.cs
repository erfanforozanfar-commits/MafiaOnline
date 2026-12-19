using UnityEngine;
using UnityEngine.UI;

namespace MafiaZone.UI
{
    public sealed class MessengerMessageView : MonoBehaviour
    {
        [SerializeField] private Text senderText;
        [SerializeField] private Text messageText;
        [SerializeField] private Text timeText;

        public void Bind(string sender, string message, string timeLabel)
        {
            if (senderText != null) senderText.text = sender ?? string.Empty;
            if (messageText != null) messageText.text = message ?? string.Empty;
            if (timeText != null) timeText.text = timeLabel ?? string.Empty;
        }
    }
}
