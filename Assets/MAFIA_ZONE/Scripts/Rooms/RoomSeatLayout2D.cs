using UnityEngine;
using UnityEngine.UI;

namespace MafiaZone.Rooms
{
    /// <summary>
    /// Builds a simple 2D seating ring for up to 20 players.
    /// Assign a seat prefab containing an Image and optional Text child.
    /// </summary>
    public sealed class RoomSeatLayout2D : MonoBehaviour
    {
        [SerializeField, Range(4, 20)] private int capacity = 20;
        [SerializeField] private RectTransform seatContainer;
        [SerializeField] private RectTransform seatPrefab;
        [SerializeField, Range(0.2f, 0.48f)] private float horizontalRadius = 0.42f;
        [SerializeField, Range(0.2f, 0.48f)] private float verticalRadius = 0.36f;

        public void BuildSeats()
        {
            if (seatContainer == null || seatPrefab == null)
            {
                Debug.LogError("RoomSeatLayout2D: Assign Seat Container and Seat Prefab.");
                return;
            }

            for (int i = seatContainer.childCount - 1; i >= 0; i--)
                Destroy(seatContainer.GetChild(i).gameObject);

            int count = Mathf.Clamp(capacity, 4, 20);
            Vector2 size = seatContainer.rect.size;

            for (int i = 0; i < count; i++)
            {
                float angle = (Mathf.PI * 2f * i / count) - Mathf.PI * 0.5f;
                Vector2 position = new Vector2(
                    Mathf.Cos(angle) * size.x * horizontalRadius,
                    Mathf.Sin(angle) * size.y * verticalRadius);

                RectTransform seat = Instantiate(seatPrefab, seatContainer);
                seat.anchorMin = new Vector2(0.5f, 0.5f);
                seat.anchorMax = new Vector2(0.5f, 0.5f);
                seat.anchoredPosition = position;
                seat.localScale = Vector3.one;
                seat.gameObject.name = "PlayerSeat_" + (i + 1);
            }
        }

        private void Start()
        {
            BuildSeats();
        }
    }
}
