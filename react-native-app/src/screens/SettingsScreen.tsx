import React from 'react';
import {ScrollView, StyleSheet, Switch, Text, View} from 'react-native';
import {useDispatch, useSelector} from 'react-redux';
import {Panel, Screen, SectionTitle} from '../components/Ui';
import type {RootState} from '../state/store';
import {colors, spacing} from '../theme/tokens';

function PreferenceRow({title, description, value, onValueChange}: {
  title: string;
  description: string;
  value: boolean;
  onValueChange: (value: boolean) => void;
}) {
  return <View style={styles.row}>
    <View style={styles.copy}>
      <Text style={styles.rowTitle}>{title}</Text>
      <Text style={styles.description}>{description}</Text>
    </View>
    <Switch
      value={value}
      onValueChange={onValueChange}
      trackColor={{false: colors.border, true: colors.primarySoft}}
      thumbColor={value ? colors.primary : '#B7B8C0'}
      accessibilityRole="switch"
      accessibilityLabel={title}
    />
  </View>;
}

export function SettingsScreen() {
  const dispatch = useDispatch();
  const preferences = useSelector((state: RootState) => state.preferences);

  return <Screen>
    <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
      <Text style={styles.eyebrow}>MAFIA ONLINE</Text>
      <Text style={styles.heading}>تنظیمات برنامه</Text>
      <Text style={styles.subtitle}>تنظیمات این بخش روی همین دستگاه ذخیره می‌شوند.</Text>

      <SectionTitle title="اعلان‌ها" />
      <Panel style={styles.panel}>
        <PreferenceRow
          title="دریافت اعلان‌ها"
          description="ترجیح دریافت اعلان‌ها؛ فعال‌سازی اعلان‌های واقعی پس از اتصال سرویس اعلان انجام می‌شود."
          value={preferences.notificationsEnabled}
          onValueChange={value => dispatch({type: 'preferences/setNotifications', payload: value})}
        />
      </Panel>

      <SectionTitle title="نمایش و دسترس‌پذیری" />
      <Panel style={styles.panel}>
        <PreferenceRow
          title="کاهش حرکت"
          description="برای تجربه آرام‌تر، انیمیشن‌های غیرضروری در بخش‌های پشتیبانی‌شده کاهش می‌یابند."
          value={preferences.reduceMotion}
          onValueChange={value => dispatch({type: 'preferences/setReduceMotion', payload: value})}
        />
        <View style={styles.separator}/>
        <PreferenceRow
          title="چیدمان فشرده"
          description="ترجیح نمایش فشرده‌تر محتوا؛ در صفحات سازگار اعمال خواهد شد."
          value={preferences.compactLayout}
          onValueChange={value => dispatch({type: 'preferences/setCompactLayout', payload: value})}
        />
      </Panel>

      <Panel style={styles.info}>
        <Text style={styles.infoTitle}>ذخیره‌سازی محلی فعال است</Text>
        <Text style={styles.infoText}>انتخاب‌های این صفحه با AsyncStorage روی دستگاه ذخیره می‌شوند. هنوز هیچ مجوز اعلان یا سرویس خارجی بدون درخواست کاربر فعال نشده است.</Text>
      </Panel>
    </ScrollView>
  </Screen>;
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  eyebrow: {color: colors.primary, fontSize: 11, letterSpacing: 2, fontWeight: '800', textAlign: 'right'},
  heading: {color: colors.text, fontSize: 25, fontWeight: '900', textAlign: 'right'},
  subtitle: {color: colors.muted, fontSize: 13, lineHeight: 22, textAlign: 'right'},
  panel: {gap: spacing.md},
  row: {flexDirection: 'row', alignItems: 'center', gap: spacing.md},
  copy: {flex: 1, gap: 5},
  rowTitle: {color: colors.text, fontSize: 14, fontWeight: '800', textAlign: 'right'},
  description: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  separator: {height: StyleSheet.hairlineWidth, backgroundColor: colors.border},
  info: {backgroundColor: colors.primarySoft, borderColor: '#66502A', gap: spacing.sm},
  infoTitle: {color: colors.primary, fontSize: 14, fontWeight: '800', textAlign: 'right'},
  infoText: {color: colors.muted, fontSize: 12, lineHeight: 21, textAlign: 'right'},
});
