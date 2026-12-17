import React from 'react';
import {ScrollView, StyleSheet, Text} from 'react-native';
import {Panel, Screen, SectionTitle} from '../components/Ui';
import {colors, spacing} from '../theme/tokens';
import {javascriptEngine, isHermesEnabled} from '../runtime/engine';

const items = [
  {label: 'حساب کاربری', value: 'ورود و ثبت‌نام هنوز متصل نشده'},
  {label: 'کیف پول', value: 'پس از اتصال حساب فعال می‌شود'},
  {label: 'گروه‌ها و کد معرف', value: 'در مرحله انتقال قابلیت‌ها'},
  {label: 'تنظیمات', value: 'در حال آماده‌سازی'},
];

export function ProfileScreen() {
  return (
    <Screen>
      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
        <Text style={styles.eyebrow}>MAFIA ONLINE</Text>
        <Text style={styles.heading}>پروفایل</Text>
        <Panel style={styles.identity}>
          <Text style={styles.avatar}>M</Text>
          <Text style={styles.identityTitle}>مهمان</Text>
          <Text style={styles.identityText}>برای نمایش اطلاعات حساب، ابتدا باید ورود و ثبت‌نام به سرویس احراز هویت متصل شود.</Text>
        </Panel>
        <SectionTitle title="موتورهای برنامه" />
        <Panel style={styles.enginePanel}>
          <Text style={styles.engineTitle}>موتور اجرای JavaScript: {javascriptEngine}</Text>
          <Text style={styles.engineStatus}>{isHermesEnabled ? 'موتور Hermes در زمان اجرا شناسایی شد.' : 'Hermes شناسایی نشد؛ موتور جایگزین فعال است.'}</Text>
          <Text style={styles.engineDetail}>Hermes برای اجرای کدهای JavaScript در برنامه React Native استفاده می‌شود.</Text>
        </Panel>
        <SectionTitle title="بخش‌های حساب" />
        {items.map(item => (
          <Panel key={item.label} style={styles.item}>
            <Text style={styles.label}>{item.label}</Text>
            <Text style={styles.value}>{item.value}</Text>
          </Panel>
        ))}
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  eyebrow: {color: colors.primary, fontSize: 11, letterSpacing: 2, fontWeight: '800', textAlign: 'right'},
  heading: {color: colors.text, fontSize: 25, fontWeight: '900', textAlign: 'right'},
  identity: {alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.xl},
  avatar: {width: 66, height: 66, borderRadius: 33, overflow: 'hidden', textAlign: 'center', textAlignVertical: 'center', backgroundColor: colors.primarySoft, color: colors.primary, fontSize: 28, fontWeight: '900'},
  identityTitle: {color: colors.text, fontSize: 18, fontWeight: '800'},
  identityText: {color: colors.muted, fontSize: 12, lineHeight: 22, textAlign: 'center'},
  enginePanel: {gap: 7, borderColor: isHermesEnabled ? colors.success : colors.danger},
  engineTitle: {color: colors.text, fontSize: 14, fontWeight: '800', textAlign: 'right'},
  engineStatus: {color: isHermesEnabled ? colors.success : colors.danger, fontSize: 12, textAlign: 'right'},
  engineDetail: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  item: {gap: 6},
  label: {color: colors.text, fontSize: 14, fontWeight: '700', textAlign: 'right'},
  value: {color: colors.muted, fontSize: 12, textAlign: 'right'},
});