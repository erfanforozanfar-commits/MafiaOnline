import React from 'react';
import {ScrollView, StyleSheet, Text, View} from 'react-native';
import {Panel, PrimaryButton, Screen, SectionTitle} from '../components/Ui';
import {colors, radius, spacing} from '../theme/tokens';

const coinPacks = [
  {coins: '۱٬۰۰۰', price: '۳۰٬۰۰۰', tag: 'شروع'},
  {coins: '۵٬۵۰۰', price: '۱۳۰٬۰۰۰', tag: 'محبوب'},
  {coins: '۱۸٬۰۰۰', price: '۳۵۰٬۰۰۰', tag: 'ویژه'},
  {coins: '۶۳٬۰۰۰', price: '۸۰۰٬۰۰۰', tag: 'بزرگ'},
];

const rarities = [
  {name: 'کمیاب', price: '۵٬۵۰۰', color: '#58A6D8'},
  {name: 'حماسی', price: '۱۰٬۸۰۰', color: '#B47BE8'},
  {name: 'افسانه‌ای', price: '۲۸۹٬۰۰۰', color: '#D6AE55'},
];

export function StoreScreen() {
  return (
    <Screen>
      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
        <Text style={styles.eyebrow}>MAFIA ONLINE</Text>
        <Text style={styles.heading}>فروشگاه</Text>
        <Text style={styles.subtitle}>سکه جمع کن و ظاهر دلخواهت را برای بازی انتخاب کن.</Text>

        <Panel style={styles.wallet}>
          <View style={styles.walletTop}>
            <View>
              <Text style={styles.walletLabel}>موجودی کیف پول</Text>
              <Text style={styles.walletValue}>— <Text style={styles.coin}>●</Text></Text>
            </View>
            <View style={styles.walletIcon}><Text style={styles.walletIconText}>◈</Text></View>
          </View>
          <Text style={styles.walletHint}>پس از ورود به حساب، موجودی واقعی نمایش داده می‌شود.</Text>
        </Panel>

        <SectionTitle title="بسته‌های سکه" />
        <View style={styles.grid}>
          {coinPacks.map(pack => (
            <Panel key={pack.coins} style={styles.pack}>
              <Text style={styles.packTag}>{pack.tag}</Text>
              <Text style={styles.packCoins}>{pack.coins}</Text>
              <Text style={styles.packUnit}>سکه</Text>
              <View style={styles.packDivider}/>
              <Text style={styles.packPrice}>{pack.price} تومان</Text>
              <Text style={styles.packNote}>خرید برای کیف پول خودت</Text>
            </Panel>
          ))}
        </View>
        <Text style={styles.mutedNote}>خرید با پول واقعی پس از اتصال امن درگاه پرداخت فعال می‌شود. هدیه‌دادن بسته سکه فعلاً غیرفعال است.</Text>

        <SectionTitle title="آیتم‌های ظاهری" />
        <Panel style={styles.itemsPanel}>
          <Text style={styles.panelIntro}>آواتارها و قاب‌ها با مالکیت دائمی</Text>
          {rarities.map(item => (
            <View key={item.name} style={styles.rarityRow}>
              <View style={[styles.rarityDot, {backgroundColor: item.color}]}/>
              <Text style={styles.rarityName}>{item.name}</Text>
              <Text style={styles.rarityPrice}>{item.price} سکه</Text>
            </View>
          ))}
          <Text style={styles.smallNote}>این قیمت‌ها پایه هستند؛ هر آواتار یا قاب می‌تواند قیمت اختصاصی داشته باشد. عرضه محدود برای این دسته تعریف نشده است.</Text>
        </Panel>

        <SectionTitle title="بازی و پاداش تصادفی" />
        <Panel style={styles.randomPanel}>
          <Text style={styles.randomTitle}>شانس دریافت سکه و جایزه</Text>
          <Text style={styles.randomText}>بخش بازی تصادفی و قوانین دریافت پاداش در مرحله بعد، مطابق تنظیمات و محدودیت‌های حساب پیاده‌سازی می‌شود.</Text>
          <PrimaryButton title="به‌زودی فعال می‌شود" />
        </Panel>
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  eyebrow: {color: colors.primary, fontSize: 11, letterSpacing: 2, fontWeight: '800', textAlign: 'right'},
  heading: {color: colors.text, fontSize: 25, fontWeight: '900', textAlign: 'right'},
  subtitle: {color: colors.muted, fontSize: 13, lineHeight: 22, textAlign: 'right'},
  wallet: {backgroundColor: '#211D16', borderColor: '#66502A', gap: spacing.sm},
  walletTop: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between'},
  walletLabel: {color: colors.muted, fontSize: 12, textAlign: 'right'},
  walletValue: {color: colors.text, fontSize: 25, fontWeight: '900', marginTop: 5},
  coin: {color: colors.primary, fontSize: 18},
  walletIcon: {width: 48, height: 48, borderRadius: 24, backgroundColor: colors.primarySoft, alignItems: 'center', justifyContent: 'center'},
  walletIconText: {color: colors.primary, fontSize: 27},
  walletHint: {color: colors.muted, fontSize: 11, textAlign: 'right'},
  grid: {flexDirection: 'row', flexWrap: 'wrap', gap: spacing.sm},
  pack: {width: '48%', flexGrow: 1, alignItems: 'center', gap: 4, padding: spacing.md},
  packTag: {color: colors.primary, fontSize: 10, fontWeight: '800'},
  packCoins: {color: colors.text, fontSize: 22, fontWeight: '900', marginTop: 5},
  packUnit: {color: colors.muted, fontSize: 11},
  packDivider: {height: 1, backgroundColor: colors.border, alignSelf: 'stretch', marginVertical: spacing.sm},
  packPrice: {color: colors.primary, fontSize: 13, fontWeight: '800'},
  packNote: {color: colors.muted, fontSize: 9, textAlign: 'center'},
  mutedNote: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  itemsPanel: {gap: spacing.md},
  panelIntro: {color: colors.muted, fontSize: 12, textAlign: 'right'},
  rarityRow: {flexDirection: 'row', alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border},
  rarityDot: {width: 10, height: 10, borderRadius: 5},
  rarityName: {flex: 1, color: colors.text, fontSize: 13, fontWeight: '700', textAlign: 'right'},
  rarityPrice: {color: colors.primary, fontSize: 12, fontWeight: '700'},
  smallNote: {color: colors.muted, fontSize: 10, lineHeight: 18, textAlign: 'right'},
  randomPanel: {gap: spacing.md, borderColor: '#66502A'},
  randomTitle: {color: colors.text, fontSize: 15, fontWeight: '800', textAlign: 'right'},
  randomText: {color: colors.muted, fontSize: 12, lineHeight: 21, textAlign: 'right'},
});
