import React from 'react';
import {ScrollView, StyleSheet, Text, View} from 'react-native';
import {Panel, PrimaryButton, Screen, SectionTitle} from '../components/Ui';
import {colors, spacing} from '../theme/tokens';

const actions = [
  {icon: '＋', title: 'ساخت اتاق جدید', detail: 'تنظیم نام، ظرفیت و عمومی یا خصوصی بودن اتاق'},
  {icon: '⌕', title: 'ورود با کد اتاق', detail: 'پیوستن به اتاق دوستان با کد اختصاصی'},
  {icon: '◉', title: 'اتاق‌های عمومی', detail: 'دیدن اتاق‌های در انتظار شروع بازی'},
];

export function RoomsScreen() {
  return (
    <Screen>
      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
        <Text style={styles.eyebrow}>MAFIA ONLINE</Text>
        <Text style={styles.heading}>اتاق‌های بازی</Text>
        <Text style={styles.subtitle}>اتاق بساز، با کد دعوت وارد شو یا اتاق‌های عمومی را پیدا کن.</Text>
        <Panel style={styles.notice}>
          <Text style={styles.noticeTitle}>اتصال آنلاین در حال آماده‌سازی است</Text>
          <Text style={styles.noticeText}>ساخت و پیوستن واقعی به اتاق پس از تکمیل اتصال امن Supabase فعال می‌شود. در این نسخه هیچ اتاق آزمایشی یا اطلاعات ساختگی نمایش داده نمی‌شود.</Text>
        </Panel>
        <SectionTitle title="امکانات اتاق‌ها" />
        {actions.map(item => (
          <Panel key={item.title} style={styles.action}>
            <Text style={styles.icon}>{item.icon}</Text>
            <View style={styles.copy}>
              <Text style={styles.actionTitle}>{item.title}</Text>
              <Text style={styles.detail}>{item.detail}</Text>
            </View>
          </Panel>
        ))}
        <PrimaryButton title="اتصال آنلاین هنوز فعال نیست" />
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  eyebrow: {color: colors.primary, fontSize: 11, letterSpacing: 2, fontWeight: '800', textAlign: 'right'},
  heading: {color: colors.text, fontSize: 25, fontWeight: '900', textAlign: 'right'},
  subtitle: {color: colors.muted, fontSize: 13, lineHeight: 23, textAlign: 'right'},
  notice: {borderColor: '#66502A', backgroundColor: '#211D16', gap: spacing.sm},
  noticeTitle: {color: colors.primary, fontSize: 15, fontWeight: '800', textAlign: 'right'},
  noticeText: {color: colors.muted, fontSize: 12, lineHeight: 22, textAlign: 'right'},
  action: {flexDirection: 'row', alignItems: 'center', gap: spacing.md},
  icon: {width: 36, color: colors.primary, fontSize: 25, textAlign: 'center'},
  copy: {flex: 1, gap: 5},
  actionTitle: {color: colors.text, fontSize: 15, fontWeight: '700', textAlign: 'right'},
  detail: {color: colors.muted, fontSize: 12, lineHeight: 20, textAlign: 'right'},
});