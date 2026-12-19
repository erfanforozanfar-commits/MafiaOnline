using UnityEngine;
using UnityEngine.UI;

namespace MafiaZone.UI
{
    public sealed class ShopItemView : MonoBehaviour
    {
        [SerializeField] private Text titleText;
        [SerializeField] private Text priceText;
        [SerializeField] private Image artworkImage;
        [SerializeField] private Button actionButton;

        public void Bind(string title, int price, Sprite artwork, UnityEngine.Events.UnityAction onSelect)
        {
            if (titleText != null) titleText.text = title;
            if (priceText != null) priceText.text = price.ToString("N0") + " COINS";
            if (artworkImage != null)
            {
                artworkImage.sprite = artwork;
                artworkImage.enabled = artwork != null;
            }

            if (actionButton != null)
            {
                actionButton.onClick.RemoveAllListeners();
                if (onSelect != null) actionButton.onClick.AddListener(onSelect);
            }
        }
    }
}
