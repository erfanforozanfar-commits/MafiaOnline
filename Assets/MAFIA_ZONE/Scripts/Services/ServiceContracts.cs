using System;
using System.Collections.Generic;
using MafiaZone.Core;

namespace MafiaZone.Services
{
    public interface IAuthenticationService
    {
        bool IsSignedIn { get; }
        void SignIn(string userName, Action<PlayerProfileData> onSuccess, Action<string> onError);
        void SignOut(Action onComplete);
    }

    public interface IRoomService
    {
        void GetRooms(Action<IReadOnlyList<RoomSummary>> onSuccess, Action<string> onError);
        void CreatePrivateRoom(string roomName, int capacity, Action<RoomSummary> onSuccess, Action<string> onError);
        void JoinRoom(string roomId, Action onSuccess, Action<string> onError);
        void LeaveRoom(Action onComplete);
    }

    public interface IChatService
    {
        event Action<string, string> MessageReceived;
        void SendMessage(string roomId, string message, Action<string> onError);
    }

    public interface IVoiceChatService
    {
        bool IsConnected { get; }
        void Connect(string roomId, Action onSuccess, Action<string> onError);
        void Disconnect();
    }
}
