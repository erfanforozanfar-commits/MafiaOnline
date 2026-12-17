using System;

namespace MafiaOnline.Networking
{
    [Serializable]
    public sealed class RequestOtpDto
    {
        public string phoneNumber;
    }

    [Serializable]
    public sealed class VerifyOtpDto
    {
        public string phoneNumber;
        public string code;
    }

    [Serializable]
    public sealed class AuthResponseDto
    {
        public bool success;
        public string accessToken;
        public string userId;
        public string displayName;
        public string message;
    }

    [Serializable]
    public sealed class CreateRoomDto
    {
        public string title;
        public bool isPrivate;
        public int capacity = 20;
        public string gameMode;
    }

    [Serializable]
    public sealed class RoomDto
    {
        public string roomId;
        public string title;
        public bool isPrivate;
        public int playerCount;
        public int capacity;
        public string status;
    }

    [Serializable]
    public sealed class RoomListDto
    {
        public RoomDto[] rooms;
    }
}