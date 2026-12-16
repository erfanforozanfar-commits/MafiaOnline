import React from 'react';
import {ScrollView, StyleSheet, Text, View} from 'react-native';
import {Panel, PrimaryButton, Screen, SectionTitle} from '../components/Ui';
import {colors, spacing} from '../theme/tokens';

const modes = [
  {title: 'بازی سریع', subtitle: 'ورود به یک بازی در دسترس', icon: '⚡'},
  {title: 'ساخت اتاق', subtitle: 'ساخت اتاق و دعوت از دوستان', icon: '＋'},
  {title: 'اتاق‌های عمومی', subtitle: 'مشاهده اتاق‌های فعال', icon: '◉'},
];

export function HomeScreen() {
  return <Screen>
    <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.content}>
      <View style={styles.header}>
        <View>
          <Text style={styles.eyebrow}>MAFIA ONLINE</Text>
          <Text style={styles.heading}>سلام، خوش آمدی</Text>
        </View>
        <View style={styles.avatar}><Text style={styles.avatarText}>M</Text></View>
      </View>
      <Panel style={styles.hero}>
        <Text style={styles.heroLabel}>آماده‌ای وارد بازی شوی؟</Text>
        <Text style={styles.heroText}>دوستانت را جمع کن و یک شب پرهیجان بساز.</Text>
        <PrimaryButton title="شروع بازی" />
      </Panel>
      <SectionTitle title="راه‌های بازی" action="مشاهده همه"/>
      {modes.map(item => <Panel key={item.title} style={styles.mode}>
        <Text style={styles.modeIcon}>{item.icon}</Text>
        <View style={styles.modeCopy}>
          <Text style={styles.modeTitle}>{item.title}</Text>
          <Text style={styles.modeSubtitle}>{item.subtitle}</Text>
        </View>
        <Text style={styles.chevron}>‹</Text>
      </Panel>)}
      <SectionTitle title="وضعیت حساب"/>
      <Panel><Text style={styles.accountText}>برای استفاده از امکانات آنلاین، وارد حساب کاربری شو.</Text></Panel>
    </ScrollView>
  </Screen>;
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  header: {flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: spacing.sm},
  eyebrow: {color: colors.primary, fontSize: 11, letterSpacing: 2, fontWeight: '800'},
  heading: {color: colors.text, fontSize: 23, fontWeight: '800', marginTop: 5},
  avatar: {width: 46, height: 46, borderRadius: 23, backgroundColor: colors.primarySoft, alignItems: 'center', justifyContent: 'center'},
  avatarText: {color: colors.primary, fontSize: 20, fontWeight: '800'},
  hero: {backgroundColor: '#201C16', borderColor: '#5C4825', gap: spacing.md},
  heroLabel: {color: colors.text, fontSize: 19, fontWeight: '800', textAlign: 'right'},
  heroText: {color: colors.muted, fontSize: 13, textAlign: 'right', lineHeight: 22},
  mode: {flexDirection: 'row', alignItems: 'center', gap: spacing.md, marginBottom: -spacing.md},
  modeIcon: {color: colors.primary, fontSize: 24, width: 36, textAlign: 'center'},
  modeCopy: {flex: 1, gap: 4},
  modeTitle: {color: colors.text, fontSize: 15, fontWeight: '700', textAlign: 'right'},
  modeSubtitle: {color: colors.muted, fontSize: 12, textAlign: 'right'},
  chevron: {color: colors.primary, fontSize: 27},
  accountText: {color: colors.muted, textAlign: 'right', lineHeight: 22},
});