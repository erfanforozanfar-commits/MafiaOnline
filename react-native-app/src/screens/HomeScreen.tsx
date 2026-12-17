import React from 'react';
import {ScrollView, StyleSheet, Text, View, Pressable} from 'react-native';
import {useNavigation} from '@react-navigation/native';
import {Panel, PrimaryButton, Screen, SectionTitle} from '../components/Ui';
import {colors, radius, spacing} from '../theme/tokens';

type Nav = {navigate: (screen: 'اتاق‌ها' | 'فروشگاه' | 'پروفایل' | 'تنظیمات') => void};

const quickActions = [
  {title: 'بازی سریع', subtitle: 'پیدا کردن اتاق برای بازی', icon: '⚡', target: 'اتاق‌ها' as const},
  {title: 'ساخت اتاق', subtitle: 'آماده‌سازی یک بازی جدید', icon: '＋', target: 'اتاق‌ها' as const},
  {title: 'فروشگاه', subtitle: 'سکه و آیتم‌های بازی', icon: '✦', target: 'فروشگاه' as const},
  {title: 'پروفایل من', subtitle: 'مشاهده حساب و آمار', icon: '◉', target: 'پروفایل' as const},
];

function ActionTile({item, onPress}: {item: typeof quickActions[number]; onPress: () => void}) {
  return <Pressable accessibilityRole="button" onPress={onPress} style={({pressed}) => [styles.actionTile, pressed && styles.pressed]}>
    <View style={styles.actionIcon}><Text style={styles.actionIconText}>{item.icon}</Text></View>
    <Text style={styles.actionTitle}>{item.title}</Text>
    <Text style={styles.actionSubtitle}>{item.subtitle}</Text>
    <Text style={styles.actionArrow}>‹</Text>
  </Pressable>;
}

function InfoPill({label, value}: {label: string; value: string}) {
  return <View style={styles.infoPill}><Text style={styles.infoValue}>{value}</Text><Text style={styles.infoLabel}>{label}</Text></View>;
}

export function HomeScreen() {
  const navigation = useNavigation<Nav>();
  return <Screen>
    <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.content}>
      <View style={styles.topBar}>
        <View style={styles.brandMark}><Text style={styles.brandMarkText}>M</Text></View>
        <View style={styles.brandCopy}>
          <Text style={styles.brandName}>MAFIA ONLINE</Text>
          <Text style={styles.brandCaption}>دنیای بازی و رقابت</Text>
        </View>
        <Pressable accessibilityRole="button" accessibilityLabel="تنظیمات" onPress={() => navigation.navigate('تنظیمات')} style={styles.settingsButton}>
          <Text style={styles.settingsGlyph}>⚙</Text>
        </Pressable>
      </View>

      <View style={styles.greetingRow}>
        <View style={styles.greetingCopy}>
          <Text style={styles.greeting}>خوش اومدی!</Text>
          <Text style={styles.greetingHint}>برای شروع، یکی از بخش‌ها رو انتخاب کن.</Text>
        </View>
        <View style={styles.onlineBadge}><View style={styles.onlineDot}/><Text style={styles.onlineText}>آماده بازی</Text></View>
      </View>

      <Panel style={styles.hero}>
        <View style={styles.heroDecor}><Text style={styles.heroDecorText}>♛</Text></View>
        <Text style={styles.heroEyebrow}>MAFIA • ONLINE</Text>
        <Text style={styles.heroTitle}>شب بازی شروع شده!</Text>
        <Text style={styles.heroDescription}>به دوستانت ملحق شو، وارد اتاق شو و بازی بعدی رو آغاز کن.</Text>
        <PrimaryButton title="رفتن به اتاق‌ها  ←" onPress={() => navigation.navigate('اتاق‌ها')}/>
        <View style={styles.heroFooter}><Text style={styles.heroFooterText}>اتاق‌های بازی و دورهمی</Text><Text style={styles.heroStar}>✦</Text></View>
      </Panel>

      <View style={styles.sectionHeading}><SectionTitle title="دسترسی سریع" action="۴ بخش"/></View>
      <View style={styles.actionGrid}>
        {quickActions.map(item => <ActionTile key={item.title} item={item} onPress={() => navigation.navigate(item.target)}/>)}
      </View>

      <SectionTitle title="حساب کاربری"/>
      <Panel style={styles.accountPanel}>
        <View style={styles.accountAvatar}><Text style={styles.accountAvatarText}>؟</Text></View>
        <View style={styles.accountCopy}>
          <Text style={styles.accountTitle}>هنوز وارد حساب نشدی</Text>
          <Text style={styles.accountHint}>برای ذخیره پیشرفت و استفاده از امکانات آنلاین، وارد حساب کاربری شو.</Text>
        </View>
        <Text style={styles.accountChevron}>‹</Text>
      </Panel>

      <SectionTitle title="میانبرهای بازی"/>
      <Panel style={styles.statsPanel}>
        <InfoPill label="اتاق‌های من" value="—"/>
        <View style={styles.statDivider}/>
        <InfoPill label="بازی‌های انجام‌شده" value="—"/>
        <View style={styles.statDivider}/>
        <InfoPill label="موجودی سکه" value="—"/>
      </Panel>
      <Text style={styles.disclaimer}>اطلاعات حساب و آمار پس از اتصال سرویس کاربری نمایش داده می‌شود.</Text>
    </ScrollView>
  </Screen>;
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  topBar: {flexDirection: 'row', alignItems: 'center', gap: spacing.md},
  brandMark: {width: 46, height: 46, borderRadius: 15, backgroundColor: colors.primarySoft, borderWidth: 1, borderColor: '#66502A', alignItems: 'center', justifyContent: 'center'},
  brandMarkText: {color: colors.primary, fontSize: 24, fontWeight: '900'},
  brandCopy: {flex: 1, gap: 3},
  brandName: {color: colors.text, fontSize: 14, fontWeight: '900', letterSpacing: 1.5},
  brandCaption: {color: colors.muted, fontSize: 11, textAlign: 'left'},
  settingsButton: {width: 42, height: 42, borderRadius: 14, backgroundColor: colors.surface, borderWidth: 1, borderColor: colors.border, alignItems: 'center', justifyContent: 'center'},
  settingsGlyph: {fontSize: 21, color: colors.text},
  greetingRow: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: spacing.sm, marginTop: spacing.sm},
  greetingCopy: {flex: 1, gap: 5},
  greeting: {color: colors.text, fontSize: 22, fontWeight: '900', textAlign: 'right'},
  greetingHint: {color: colors.muted, fontSize: 12, textAlign: 'right'},
  onlineBadge: {flexDirection: 'row', alignItems: 'center', gap: 6, backgroundColor: '#163329', paddingHorizontal: 10, paddingVertical: 7, borderRadius: radius.pill},
  onlineDot: {width: 7, height: 7, borderRadius: 4, backgroundColor: colors.success},
  onlineText: {color: '#8DD6B8', fontSize: 10, fontWeight: '700'},
  hero: {backgroundColor: '#211D16', borderColor: '#594727', overflow: 'hidden', gap: spacing.md, padding: spacing.xl},
  heroDecor: {position: 'absolute', top: 8, right: 16, opacity: 0.13},
  heroDecorText: {fontSize: 100, color: colors.primary},
  heroEyebrow: {color: colors.primary, fontSize: 10, fontWeight: '900', letterSpacing: 2, textAlign: 'right'},
  heroTitle: {color: colors.text, fontSize: 24, fontWeight: '900', textAlign: 'right'},
  heroDescription: {color: '#C0B9AA', fontSize: 13, lineHeight: 23, textAlign: 'right'},
  heroFooter: {flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', borderTopWidth: 1, borderTopColor: '#493B26', paddingTop: spacing.sm},
  heroFooterText: {color: '#B9A783', fontSize: 11},
  heroStar: {color: colors.primary, fontSize: 16},
  sectionHeading: {marginBottom: -spacing.sm},
  actionGrid: {flexDirection: 'row', flexWrap: 'wrap', gap: spacing.md},
  actionTile: {width: '48%', flexGrow: 1, minHeight: 138, padding: spacing.md, backgroundColor: colors.surface, borderColor: colors.border, borderWidth: 1, borderRadius: radius.lg, gap: 6},
  pressed: {opacity: 0.78, transform: [{scale: 0.98}]},
  actionIcon: {width: 34, height: 34, borderRadius: 11, backgroundColor: colors.primarySoft, alignItems: 'center', justifyContent: 'center', marginBottom: 3},
  actionIconText: {color: colors.primary, fontSize: 19, fontWeight: '800'},
  actionTitle: {color: colors.text, fontSize: 14, fontWeight: '800', textAlign: 'right'},
  actionSubtitle: {color: colors.muted, fontSize: 10, textAlign: 'right'},
  actionArrow: {position: 'absolute', left: 12, bottom: 10, color: colors.primary, fontSize: 21},
  accountPanel: {flexDirection: 'row', alignItems: 'center', gap: spacing.md},
  accountAvatar: {width: 42, height: 42, borderRadius: 21, backgroundColor: colors.surfaceElevated, alignItems: 'center', justifyContent: 'center'},
  accountAvatarText: {color: colors.muted, fontSize: 19, fontWeight: '800'},
  accountCopy: {flex: 1, gap: 5},
  accountTitle: {color: colors.text, fontSize: 13, fontWeight: '800', textAlign: 'right'},
  accountHint: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  accountChevron: {color: colors.primary, fontSize: 24},
  statsPanel: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-around', paddingVertical: spacing.lg},
  infoPill: {flex: 1, alignItems: 'center', gap: 7},
  infoValue: {color: colors.primary, fontSize: 17, fontWeight: '900'},
  infoLabel: {color: colors.muted, fontSize: 10, textAlign: 'center'},
  statDivider: {width: 1, height: 32, backgroundColor: colors.border},
  disclaimer: {color: colors.muted, fontSize: 10, textAlign: 'center', marginTop: -spacing.sm},
});
