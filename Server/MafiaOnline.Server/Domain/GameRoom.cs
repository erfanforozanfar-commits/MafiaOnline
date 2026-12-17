using System.Security.Cryptography;

namespace MafiaOnline.Server.Domain;

public sealed class GameRoom
{
    private readonly object gate = new();
    private readonly List<GamePlayer> players = new();
    private readonly Dictionary<string, string> votes = new(StringComparer.Ordinal);
    private readonly Dictionary<string, PlayerRole> secretRoles = new(StringComparer.Ordinal);

    public string Id { get; }
    public string Title { get; }
    public bool IsPrivate { get; }
    public int Capacity { get; }
    public GamePhase Phase { get; private set; } = GamePhase.Waiting;

    public GameRoom(string id, string title, bool isPrivate, int capacity = 20)
    {
        if (string.IsNullOrWhiteSpace(id)) throw new ArgumentException("Room id is required.", nameof(id));
        if (string.IsNullOrWhiteSpace(title)) throw new ArgumentException("Room title is required.", nameof(title));
        if (capacity is < 4 or > 20) throw new ArgumentOutOfRangeException(nameof(capacity), "Capacity must be between 4 and 20.");
        Id = id;
        Title = title.Trim();
        IsPrivate = isPrivate;
        Capacity = capacity;
    }

    public IReadOnlyList<PublicPlayer> GetPublicPlayers()
    {
        lock (gate)
            return players.Select(p => new PublicPlayer(p.Id, p.DisplayName, p.IsAlive)).ToArray();
    }

    public bool Join(string playerId, string displayName)
    {
        lock (gate)
        {
            if (Phase != GamePhase.Waiting || players.Count >= Capacity) return false;
            if (string.IsNullOrWhiteSpace(playerId) || string.IsNullOrWhiteSpace(displayName)) return false;
            if (players.Any(p => p.Id == playerId)) return false;
            players.Add(new GamePlayer { Id = playerId, DisplayName = displayName.Trim() });
            return true;
        }
    }

    public bool Start(string hostPlayerId)
    {
        lock (gate)
        {
            if (Phase != GamePhase.Waiting || players.Count < 4) return false;
            if (players.Count == 0 || players[0].Id != hostPlayerId) return false;

            AssignRolesOnServer();
            Phase = GamePhase.Night;
            return true;
        }
    }

    // Private role lookup is intended only for an authenticated server-to-player response.
    public PlayerRole? GetPrivateRole(string playerId)
    {
        lock (gate)
            return secretRoles.TryGetValue(playerId, out var role) ? role : null;
    }

    public VoteResult CastVote(string voterId, string targetPlayerId)
    {
        lock (gate)
        {
            if (Phase != GamePhase.Voting)
                return new VoteResult(false, false, "Voting is not open.");
            var voter = players.FirstOrDefault(p => p.Id == voterId && p.IsAlive);
            var target = players.FirstOrDefault(p => p.Id == targetPlayerId && p.IsAlive);
            if (voter is null || target is null)
                return new VoteResult(false, false, "Player is unavailable.");
            if (voterId == targetPlayerId)
                return new VoteResult(false, false, "Self-voting is not allowed.");
            if (votes.ContainsKey(voterId))
                return new VoteResult(false, false, "Vote already submitted.");

            votes[voterId] = targetPlayerId;
            voter.HasVoted = true;
            var eligibleVoters = players.Count(p => p.IsAlive);
            var finished = votes.Count == eligibleVoters;
            if (finished) ResolveVoting();
            return new VoteResult(true, finished, finished ? "Voting completed." : "Vote accepted.");
        }
    }

    public bool OpenDiscussion()
    {
        lock (gate)
        {
            if (Phase != GamePhase.Night) return false;
            Phase = GamePhase.DayDiscussion;
            return true;
        }
    }

    public bool OpenVoting()
    {
        lock (gate)
        {
            if (Phase != GamePhase.DayDiscussion) return false;
            votes.Clear();
            foreach (var player in players) player.HasVoted = false;
            Phase = GamePhase.Voting;
            return true;
        }
    }

    public PublicRoom ToPublicRoom()
    {
        lock (gate)
            return new PublicRoom(Id, Title, IsPrivate, Capacity, players.Count, Phase,
                players.Select(p => new PublicPlayer(p.Id, p.DisplayName, p.IsAlive)).ToArray());
    }

    private void AssignRolesOnServer()
    {
        var count = players.Count;
        var mafiaCount = Math.Max(1, count / 4);
        var roles = new List<PlayerRole>();
        for (var i = 0; i < mafiaCount; i++) roles.Add(PlayerRole.Mafia);
        roles.Add(PlayerRole.Detective);
        roles.Add(PlayerRole.Doctor);
        while (roles.Count < count) roles.Add(PlayerRole.Citizen);

        for (var i = roles.Count - 1; i > 0; i--)
        {
            var j = RandomNumberGenerator.GetInt32(i + 1);
            (roles[i], roles[j]) = (roles[j], roles[i]);
        }

        secretRoles.Clear();
        for (var i = 0; i < players.Count; i++)
        {
            players[i].Role = roles[i];
            secretRoles[players[i].Id] = roles[i];
        }
    }

    private void ResolveVoting()
    {
        var tally = votes.Values.GroupBy(id => id)
            .Select(group => new { Target = group.Key, Count = group.Count() })
            .OrderByDescending(item => item.Count)
            .ToArray();

        if (tally.Length > 0 && (tally.Length == 1 || tally[0].Count > tally[1].Count))
        {
            var eliminated = players.FirstOrDefault(p => p.Id == tally[0].Target);
            if (eliminated is not null) eliminated.IsAlive = false;
        }

        votes.Clear();
        Phase = players.Count(p => p.IsAlive) <= 2 ? GamePhase.Finished : GamePhase.Night;
    }
}