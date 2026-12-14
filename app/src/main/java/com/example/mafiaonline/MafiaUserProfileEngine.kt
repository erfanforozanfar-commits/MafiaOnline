package com.example.mafiaonline

/**
 * Shared profile rules and lightweight completion metrics for the player profile.
 * Public fields are limited to nickname, avatar, bio and preferred game role.
 */
data class MafiaUserProfileDetails(
    val bio: String = "",
    val favoriteRole: String = "فرقی ندارد"
)

object MafiaUserProfileEngine {
    const val MAX_BIO_LENGTH = 120
    val favoriteRoles = listOf("فرقی ندارد", "مافیا", "شهروند", "کارآگاه", "پزشک")

    fun sanitizeBio(value: String): String =
        value.trim().replace(Regex("\\s+"), " ").take(MAX_BIO_LENGTH)

    fun completionPercent(
        firstName: String,
        lastName: String,
        nickname: String,
        birthDate: String,
        bio: String,
        hasAvatar: Boolean
    ): Int {
        val completed = listOf(
            firstName.isNotBlank(),
            lastName.isNotBlank(),
            nickname.isNotBlank(),
            birthDate.isNotBlank(),
            bio.isNotBlank(),
            hasAvatar
        ).count { it }
        return (completed * 100) / 6
    }
}
