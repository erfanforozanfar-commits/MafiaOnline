import React, {useMemo, useState} from 'react';
import {ScrollView, StyleSheet, Text, TextInput, View, Pressable} from 'react-native';
import {Panel, Screen, SectionTitle} from '../components/Ui';
import {colors, radius, spacing} from '../theme/tokens';

type RoomFilter = 'همه' | 'عمومی' | 'دعوتی';

const filters: RoomFilter[] = ['همه', 'عمومی', 'دعوتی'];

function FeatureCard({symbol, title, description, tag}: {symbol: string; title: string; description: string; tag: string}) {
  return (
    <Panel style={styles.featureCard}>
      <View style={styles.featureTop}>
        <View style={styles.featureIcon}><Text style={styles.featureSymbol}>{symbol}</Text></View>
        <View style={styles.comingTag}><Text style={styles.comingText}>{tag}</Text></View>
      </View>
      <Text style={styles.featureTitle}>{title}</Text>
      <Text style={styles.featureDescription}>{description}</Text>
    </Panel>
  );
}

export function RoomsScreen() {
  const [filter, setFilter] = useState<RoomFilter>('همه');
  const [roomCode, setRoomCode] = useState('');
  const helperText = useMemo(() => {
    if (filter === 'عمومی') return 'وقتی اتصال آنلاین فعال شود، اتاق‌های عمومی اینجا نمایش داده می‌شوند.';
    if (filter === 'دعوتی') return 'اتاق‌هایی که با کد دعوت در دسترس تو هستند، اینجا نمایش داده می‌شوند.';
    return 'با فعال شدن سرویس آنلاین، اتاق‌های قابل ورود در این بخش فهرست می‌شوند.';
  }, [filter]);

  return (
    <Screen>
      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false} keyboardShouldPersistTaps="handled">
        <View style={styles.header}>
          <View style={styles.headerMark}><Text style={styles.headerMarkText}>♟</Text></View>
          <View style={styles.headerCopy}>
            <Text style={styles.eyebrow}>MAFIA • MATCH CENTER</Text>
            <Text style={styles.heading}>اتاق‌های بازی</Text>
            <Text style={styles.subtitle}>اتاق بساز، دعوت دوستانت را بپذیر و برای شروع بازی آماده شو.</Text>
          </View>
        </View>

        <Panel style={styles.statusPanel}>
          <View style={styles.statusTop}>
            <View style={styles.statusDot}/>
            <Text style={styles.statusLabel}>سرویس آنلاین هنوز متصل نیست</Text>
          </View>
          <Text style={styles.statusDescription}>طراحی بخش اتاق‌ها آماده شده است. برای نمایش اتاق‌های واقعی و فعال‌سازی ساخت یا ورود، اتصال امن Supabase باید تکمیل شود.</Text>
          <View style={styles.statusFooter}>
            <Text style={styles.statusFooterText}>وضعیت سرویس</Text>
            <Text style={styles.statusValue}>در انتظار اتصال</Text>
          </View>
        </Panel>

        <SectionTitle title="شروع سریع" action="۳ قابلیت"/>
        <View style={styles.featureGrid}>
          <FeatureCard symbol="＋" title="ساخت اتاق" description="انتخاب نام، ظرفیت، حالت عضویت و تنظیمات بازی" tag="به‌زودی"/>
          <FeatureCard symbol="⌕" title="ورود با کد" description="پیوستن به اتاق خصوصی با کد دعوت" tag="به‌زودی"/>
          <FeatureCard symbol="◉" title="بازی سریع" description="پیدا کردن اتاق مناسب برای شروع بازی" tag="به‌زودی"/>
        </View>

        <SectionTitle title="ورود با کد اتاق"/>
        <Panel style={styles.joinPanel}>
          <Text style={styles.inputLabel}>کد دعوت اتاق</Text>
          <TextInput
            value={roomCode}
            onChangeText={setRoomCode}
            placeholder="مثلاً MAFIA-123"
            placeholderTextColor={colors.muted}
            autoCapitalize="characters"
            editable={false}
            style={styles.codeInput}
            textAlign="center"
            accessibilityLabel="کد دعوت اتاق"
          />
          <View style={styles.disabledButton}>
            <Text style={styles.disabledButtonText}>ورود به اتاق پس از اتصال فعال می‌شود</Text>
          </View>
          <Text style={styles.inputHint}>در حال حاضر امکان ارسال یا بررسی کد وجود ندارد.</Text>
        </Panel>

        <View style={styles.listHeading}>
          <SectionTitle title="فهرست اتاق‌ها"/>
        </View>
        <View style={styles.filterRow}>
          {filters.map(item => {
            const active = filter === item;
            return (
              <Pressable key={item} accessibilityRole="button" accessibilityState={{selected: active}} onPress={() => setFilter(item)} style={[styles.filterChip, active && styles.filterChipActive]}>
                <Text style={[styles.filterText, active && styles.filterTextActive]}>{item}</Text>
              </Pressable>
            );
          })}
        </View>
        <Panel style={styles.emptyPanel}>
          <View style={styles.emptyIcon}><Text style={styles.emptyGlyph}>♧</Text></View>
          <Text style={styles.emptyTitle}>هنوز اتاقی برای نمایش نیست</Text>
          <Text style={styles.emptyDescription}>{helperText}</Text>
          <View style={styles.emptyDivider}/>
          <Text style={styles.emptyFootnote}>هیچ اتاق یا بازیکن آزمایشی نمایش داده نمی‌شود.</Text>
        </Panel>

        <Panel style={styles.rulesPanel}>
          <Text style={styles.rulesTitle}>قبل از ساخت اتاق</Text>
          <View style={styles.ruleRow}><Text style={styles.ruleText}>تنظیمات اتاق و حالت عضویت توسط سازنده تعیین می‌شود.</Text><Text style={styles.ruleBullet}>•</Text></View>
          <View style={styles.ruleRow}><Text style={styles.ruleText}>اتاق‌های خصوصی فقط با دعوت یا کد قابل دسترسی خواهند بود.</Text><Text style={styles.ruleBullet}>•</Text></View>
          <View style={styles.ruleRow}><Text style={styles.ruleText}>شروع بازی پس از آماده بودن بازیکنان و تأیید تنظیمات انجام می‌شود.</Text><Text style={styles.ruleBullet}>•</Text></View>
        </Panel>
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  content: {gap: spacing.lg, paddingBottom: spacing.xxl},
  header: {flexDirection: 'row', alignItems: 'center', gap: spacing.md, paddingVertical: spacing.xs},
  headerMark: {width: 52, height: 58, borderRadius: 17, backgroundColor: colors.primarySoft, borderWidth: 1, borderColor: '#66502A', alignItems: 'center', justifyContent: 'center'},
  headerMarkText: {fontSize: 30, color: colors.primary},
  headerCopy: {flex: 1, gap: 5},
  eyebrow: {color: colors.primary, fontSize: 9, fontWeight: '900', letterSpacing: 1.5, textAlign: 'right'},
  heading: {color: colors.text, fontSize: 24, fontWeight: '900', textAlign: 'right'},
  subtitle: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  statusPanel: {backgroundColor: '#211D16', borderColor: '#594727', gap: spacing.sm},
  statusTop: {flexDirection: 'row', alignItems: 'center', justifyContent: 'flex-start', gap: 8},
  statusDot: {width: 8, height: 8, borderRadius: 4, backgroundColor: colors.primary},
  statusLabel: {color: colors.primary, fontSize: 13, fontWeight: '800'},
  statusDescription: {color: '#C0B9AA', fontSize: 11, lineHeight: 21, textAlign: 'right'},
  statusFooter: {borderTopWidth: 1, borderTopColor: '#493B26', paddingTop: spacing.sm, flexDirection: 'row', justifyContent: 'space-between'},
  statusFooterText: {color: '#B9A783', fontSize: 10},
  statusValue: {color: colors.primary, fontSize: 10, fontWeight: '800'},
  featureGrid: {gap: spacing.sm},
  featureCard: {gap: spacing.sm, padding: spacing.md},
  featureTop: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between'},
  featureIcon: {width: 38, height: 38, borderRadius: 12, backgroundColor: colors.primarySoft, alignItems: 'center', justifyContent: 'center'},
  featureSymbol: {color: colors.primary, fontSize: 22, fontWeight: '800'},
  comingTag: {backgroundColor: colors.surfaceElevated, paddingHorizontal: 10, paddingVertical: 5, borderRadius: radius.pill},
  comingText: {color: colors.muted, fontSize: 9, fontWeight: '700'},
  featureTitle: {color: colors.text, fontSize: 14, fontWeight: '800', textAlign: 'right'},
  featureDescription: {color: colors.muted, fontSize: 11, lineHeight: 19, textAlign: 'right'},
  joinPanel: {gap: spacing.sm},
  inputLabel: {color: colors.text, fontSize: 12, fontWeight: '700', textAlign: 'right'},
  codeInput: {minHeight: 48, borderRadius: radius.md, borderWidth: 1, borderColor: colors.border, backgroundColor: colors.background, color: colors.text, paddingHorizontal: spacing.md, fontSize: 14, opacity: 0.65},
  disabledButton: {minHeight: 46, borderRadius: radius.md, backgroundColor: colors.surfaceElevated, justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.md},
  disabledButtonText: {color: colors.muted, fontSize: 11, fontWeight: '700'},
  inputHint: {color: colors.muted, fontSize: 10, textAlign: 'right'},
  listHeading: {marginBottom: -spacing.sm},
  filterRow: {flexDirection: 'row', gap: spacing.sm, justifyContent: 'flex-end'},
  filterChip: {paddingHorizontal: 17, paddingVertical: 9, borderRadius: radius.pill, backgroundColor: colors.surface, borderWidth: 1, borderColor: colors.border},
  filterChipActive: {backgroundColor: colors.primarySoft, borderColor: '#66502A'},
  filterText: {color: colors.muted, fontSize: 11, fontWeight: '700'},
  filterTextActive: {color: colors.primary},
  emptyPanel: {alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.xl},
  emptyIcon: {width: 54, height: 54, borderRadius: 18, backgroundColor: colors.surfaceElevated, alignItems: 'center', justifyContent: 'center'},
  emptyGlyph: {color: colors.primary, fontSize: 28},
  emptyTitle: {color: colors.text, fontSize: 14, fontWeight: '800'},
  emptyDescription: {color: colors.muted, fontSize: 11, lineHeight: 20, textAlign: 'center'},
  emptyDivider: {height: 1, width: '100%', backgroundColor: colors.border, marginVertical: spacing.xs},
  emptyFootnote: {color: colors.muted, fontSize: 9},
  rulesPanel: {gap: spacing.md, backgroundColor: colors.surfaceElevated},
  rulesTitle: {color: colors.primary, fontSize: 13, fontWeight: '800', textAlign: 'right'},
  ruleRow: {flexDirection: 'row', alignItems: 'flex-start', gap: spacing.sm},
  ruleBullet: {color: colors.primary, fontSize: 15},
  ruleText: {flex: 1, color: colors.muted, fontSize: 10, lineHeight: 18, textAlign: 'right'},
});
