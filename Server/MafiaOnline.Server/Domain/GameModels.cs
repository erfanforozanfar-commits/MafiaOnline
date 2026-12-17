namespace MafiaOnline.Server.Domain;

public enum GamePhase
{
    Waiting,
    Night,
    DayDiscussion,
    Voting,
    Finished
}

public enum PlayerRole
{
    Citizen,
    Mafia,
    Detective,
    Doctor
}

public sealed class GamePlayer
{
    public required string Id { get; init; }
    public required string DisplayName { get; init; }
    public bool IsAlive { get; internal set; } = true;
    public bool HasVoted { get; internal set; }
    internal PlayerRole Role { get; set; }
}

public sealed record PublicPlayer(string Id, string DisplayName, bool IsAlive);

public sealed record PublicRoom(
    string RoomId,
    string Title,
    bool IsPrivate,
    int Capacity,
    int PlayerCount,
    GamePhase Phase,
    IReadOnlyList<PublicPlayer> Players);

public sealed record VoteResult(bool Accepted, bool RoundFinished, string? Message);