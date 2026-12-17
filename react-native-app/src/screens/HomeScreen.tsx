import React, {useState} from 'react';
import {ScrollView, StyleSheet, Text, TextInput, View, Pressable} from 'react-native';
import {useNavigation} from '@react-navigation/native';
import {Panel, PrimaryButton, Screen, SectionTitle} from '../components/Ui';
import {colors, radius, spacing} from '../theme/tokens';

type Nav = {navigate: (screen: 'اتاق‌ها' | 'فروشگاه' | 'پروفایل' | 'تنظیمات') => void};

const games = [
  {title: 'مافیا', subtitle: 'بازی نقش‌آفرینی', icon: '♟', color: '#F6D6D6'},
  {title: 'جوکر', subtitle: 'سناریوی جوکر', icon: '🃏', color: '#D9F0E1'},
  {title: 'بازی گروهی', subtitle: 'دورهمی دوستان', icon: '🎲', color: '#E8E0FA'},
  {title: 'چالش‌ها', subtitle: 'سرگرمی و رقابت', icon: '🏆', color: '#DCECF5'},
  {title: 'حدس کلمه', subtitle: 'بازی فکری', icon: '💬', color: '#FCE5D6'},
  {title: 'Heads Up', subtitle: 'حدس سریع', icon: '🎭', color: '#E9DDFB'},
  {title: 'بازی‌های بیشتر', subtitle: 'به‌زودی', icon: '＋', color: '#F8E3E8'},
];

function GameTile({item, onPress}: {item: typeof games[number]; onPress: () => void}) {
  return <Pressable accessibilityRole="button" onPress={onPress} style={({pressed}) => [styles.gameTile, {backgroundColor: item.color}, pressed && styles.pressed]}>
    <Text style={styles.gameIcon}>{item.icon}</Text>
    <Text style={styles.gameTitle}>{item.title}</Text>
    <Text style={styles.gameSubtitle}>{item.subtitle}</Text>
  </Pressable>;
}

export function HomeScreen() {
  const navigation = useNavigation<Nav>();
  const [search, setSearch] = useState('');
  return <Screen>
    <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.content} keyboardShouldPersistTaps="handled">
      <View style={styles.topBar}>
        <View style={styles.topActions}>
          <Pressable accessibilityRole="button" onPress={() => navigation.navigate('فروشگاه')} style={styles.topIcon}><Text style={styles.topIconText}>🎁</Text></Pressable>
          <Pressable accessibilityRole="button" onPress={() => navigation.navigate('فروشگاه')} style={styles.topIcon}><Text style={styles.topIconText}>🏆</Text></Pressable>
        </View>
        <Pressable accessibilityRole="button" onPress={() => navigation.navigate('پروفایل')} style={styles.profileShortcut}>
          <Text style={styles.homeLabel}>خانه</Text>
          <View style={styles.avatar}><Text style={styles.avatarText}>م</Text></View>
        </Pressable>
      </View>

      <View style={styles.searchBox}>
        <Text style={styles.searchGlyph}>⌕</Text>
        <TextInput value={search} onChangeText={setSearch} placeholder="جست‌وجوی بازی، اتاق یا دوست..." placeholderTextColor={colors.muted} style={styles.searchInput} textAlign="right" returnKeyType="search"/>
      </View>

      <Pressable accessibilityRole="button" onPress={() => navigation.navigate('اتاق‌ها')} style={styles.banner}>
        <View style={styles.bannerArt}><Text style={styles.bannerMegaphone}>📣</Text><Text style={styles.bannerSpark}>✦  ✧  ✦</Text></View>
        <View style={styles.bannerCopy}>
          <Text style={styles.bannerEyebrow}>MAFIA ONLINE</Text>
          <Text style={styles.bannerTitle}>از جوابت جا نمونی!</Text>
          <Text style={styles.bannerDescription}>بازی‌های گروهی و دورهمی‌های آنلاین</Text>
          <Text style={styles.bannerLink}>مشاهده اتاق‌ها  ←</Text>
        </View>
      </Pressable>

      <View style={styles.sectionHeader}>
        <Text style={styles.sectionHint}>برای شروع انتخاب کن</Text>
        <SectionTitle title="بازی‌های فوری"/>
      </View>
      <View style={styles.gamesGrid}>
        {games.map(item => <GameTile key={item.title} item={item} onPress={() => navigation.navigate('اتاق‌ها')}/>)}
      </View>

      <View style={styles.sectionHeader}>
        <Text style={styles.sectionHint}>اتاق‌های قابل ورود</Text>
        <SectionTitle title="روم‌های گپ و گفت و بازی"/>
      </View>
      <Panel style={styles.roomsPanel}>
        <View style={styles.roomEmptyIcon}><Text style={styles.roomEmptyGlyph}>♟</Text></View>
        <Text style={styles.roomEmptyTitle}>هنوز اتاق فعالی پیدا نشد</Text>
        <Text style={styles.roomEmptyDescription}>بعد از اتصال سرویس آنلاین، اتاق‌های واقعی و دوستانت در این قسمت نمایش داده می‌شوند.</Text>
        <PrimaryButton title="رفتن به اتاق‌ها" onPress={() => navigation.navigate('اتاق‌ها')}/>
      </Panel>
      <View style={styles.bottomActions}>
        <Pressable accessibilityRole="button" onPress={() => navigation.navigate('اتاق‌ها')} style={styles.createButton}>
          <Text style={styles.createButtonText}>＋  ساخت اتاق</Text>
        </Pressable>
        <Pressable accessibilityRole="button" onPress={() => navigation.navigate('فروشگاه')} style={styles.storeButton}>
          <Text style={styles.storeButtonText}>رفتن به فروشگاه</Text>
        </Pressable>
      </View>
      <Text style={styles.disclaimer}>فهرست اتاق‌ها و اطلاعات زنده پس از اتصال امن سرویس نمایش داده می‌شود.</Text>
    </ScrollView>
  </Screen>;
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  topBar: {flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center'},
  topActions: {flexDirection: 'row', gap: spacing.sm},
  topIcon: {width: 38, height: 38, borderRadius: 13, backgroundColor: colors.surface, borderWidth: 1, borderColor: colors.border, alignItems: 'center', justifyContent: 'center'},
  topIconText: {fontSize: 18},
  profileShortcut: {flexDirection: 'row', alignItems: 'center', gap: spacing.sm},
  homeLabel: {color: colors.text, fontSize: 15, fontWeight: '800'},
  avatar: {width: 42, height: 42, borderRadius: 21, backgroundColor: colors.primarySoft, borderWidth: 1, borderColor: '#7652C9', alignItems: 'center', justifyContent: 'center'},
  avatarText: {color: colors.primary, fontSize: 20, fontWeight: '900'},
  searchBox: {minHeight: 46, flexDirection: 'row', alignItems: 'center', backgroundColor: colors.surface, borderColor: colors.border, borderWidth: 1, borderRadius: radius.md, paddingHorizontal: spacing.md, gap: spacing.sm},
  searchGlyph: {fontSize: 25, color: colors.muted},
  searchInput: {flex: 1, color: colors.text, fontSize: 12, paddingVertical: 8},
  banner: {minHeight: 142, borderRadius: radius.xl, overflow: 'hidden', backgroundColor: '#5420B8', borderWidth: 1, borderColor: '#8D5BE8', flexDirection: 'row', alignItems: 'center', padding: spacing.lg},
  bannerArt: {flex: 0.8, alignItems: 'center', justifyContent: 'center'},
  bannerMegaphone: {fontSize: 55},
  bannerSpark: {color: '#F8D56A', fontSize: 19, fontWeight: '900'},
  bannerCopy: {flex: 1.2, gap: 7, alignItems: 'flex-end'},
  bannerEyebrow: {color: '#E9D9FF', fontSize: 9, fontWeight: '900', letterSpacing: 1.5},
  bannerTitle: {color: '#FFFFFF', fontSize: 19, fontWeight: '900', textAlign: 'right'},
  bannerDescription: {color: '#E9D9FF', fontSize: 10, textAlign: 'right'},
  bannerLink: {color: '#FFE58A', fontSize: 10, fontWeight: '800'},
  sectionHeader: {flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: -spacing.sm},
  sectionHint: {color: colors.muted, fontSize: 9},
  gamesGrid: {flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'center', gap: spacing.sm},
  gameTile: {width: '23%', minWidth: 72, flexGrow: 1, minHeight: 105, borderRadius: radius.lg, alignItems: 'center', justifyContent: 'center', padding: spacing.xs, gap: 4},
  pressed: {opacity: 0.8, transform: [{scale: 0.98}]},
  gameIcon: {fontSize: 29},
  gameTitle: {color: '#26212C', fontSize: 11, fontWeight: '900', textAlign: 'center'},
  gameSubtitle: {color: '#61596B', fontSize: 8, textAlign: 'center'},
  roomsPanel: {alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.xl},
  roomEmptyIcon: {width: 52, height: 52, borderRadius: 18, backgroundColor: colors.primarySoft, alignItems: 'center', justifyContent: 'center'},
  roomEmptyGlyph: {color: colors.primary, fontSize: 27},
  roomEmptyTitle: {color: colors.text, fontSize: 14, fontWeight: '900'},
  roomEmptyDescription: {color: colors.muted, fontSize: 10, lineHeight: 19, textAlign: 'center'},
  bottomActions: {flexDirection: 'row', gap: spacing.sm},
  createButton: {flex: 1, minHeight: 46, borderRadius: radius.pill, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center'},
  createButtonText: {color: '#FFFFFF', fontSize: 12, fontWeight: '900'},
  storeButton: {flex: 1, minHeight: 46, borderRadius: radius.pill, backgroundColor: colors.surface, borderWidth: 1, borderColor: colors.border, alignItems: 'center', justifyContent: 'center'},
  storeButtonText: {color: colors.text, fontSize: 11, fontWeight: '800'},
  disclaimer: {color: colors.muted, fontSize: 9, textAlign: 'center'},
});
