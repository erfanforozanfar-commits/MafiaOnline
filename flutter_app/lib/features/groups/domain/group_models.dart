enum GroupMembershipMode { open, approval }
enum GroupStatus { active, inactive, deleted }
enum GroupRole { member, deputy, manager, platformAdmin }

class MafiaGroup {
  const MafiaGroup({
    required this.id,
    required this.name,
    required this.referralCode,
    required this.ownerId,
    this.deputyId,
    this.membershipMode = GroupMembershipMode.approval,
    this.status = GroupStatus.active,
    this.memberCount = 0,
    this.tagColor = 0xFFB88A52,
  }) : assert(memberCount >= 0 && memberCount <= 500);

  final String id;
  final String name;
  final String referralCode;
  final String ownerId;
  final String? deputyId;
  final GroupMembershipMode membershipMode;
  final GroupStatus status;
  final int memberCount;
  final int tagColor;

  bool get canCreateRooms => status == GroupStatus.active;
  bool get canPlay => status == GroupStatus.active;
  bool get canAcceptMembers => status == GroupStatus.active && memberCount < 500;
  bool get canTransferOwnership => false;

  GroupRole roleFor(String userId) {
    if (userId == ownerId) return GroupRole.manager;
    if (userId == deputyId) return GroupRole.deputy;
    return GroupRole.member;
  }

  bool canManageMembership(String userId) =>
      userId == ownerId || userId == deputyId;

  bool canChangeTagColor(String userId) => userId == ownerId;
  bool canPlatformManageStatus(String userId, {required String platformAdminId}) => userId == platformAdminId;
  bool canPlatformViewMemberDetails(String userId, {required String platformAdminId}) => userId == platformAdminId;
  bool canPlatformDeleteGroup(String userId, {required String platformAdminId}) => userId == platformAdminId;
  bool canRequestAssistantAppointment(String userId) => userId == ownerId;
  bool canRequestNameChange(String userId) => userId == ownerId;
}

class GroupJoinRequest {
  const GroupJoinRequest({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.displayName,
    required this.createdAt,
  });

  final String id;
  final String groupId;
  final String userId;
  final String displayName;
  final DateTime createdAt;
}

class GroupCreationRequest {
  const GroupCreationRequest({
    required this.groupName,
    required this.requestedBy,
    required this.createdAt,
    this.status = 'pending',
  });

  final String groupName;
  final String requestedBy;
  final DateTime createdAt;
  final String status;
}
