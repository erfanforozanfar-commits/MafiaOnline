import React, {PropsWithChildren} from 'react';
import {ActivityIndicator, Pressable, StyleSheet, Text, View, ViewStyle} from 'react-native';
import {colors, radius, spacing} from '../theme/tokens';

export function Screen({children}: PropsWithChildren) {
  return <View style={styles.screen}>{children}</View>;
}

export function Panel({children, style}: PropsWithChildren<{style?: ViewStyle}>) {
  return <View style={[styles.panel, style]}>{children}</View>;
}

export function SectionTitle({title, action}: {title: string; action?: string}) {
  return <View style={styles.sectionRow}>
    <Text style={styles.sectionTitle}>{title}</Text>
    {action ? <Text style={styles.action}>{action}</Text> : null}
  </View>;
}

export function PrimaryButton({title, onPress, loading = false}: {title: string; onPress?: () => void; loading?: boolean}) {
  return <Pressable accessibilityRole="button" onPress={onPress} style={({pressed}) => [styles.button, pressed && styles.pressed]}>
    {loading ? <ActivityIndicator color={colors.background}/> : <Text style={styles.buttonText}>{title}</Text>}
  </Pressable>;
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: colors.background, padding: spacing.lg},
  panel: {backgroundColor: colors.surface, borderColor: colors.border, borderWidth: 1, borderRadius: radius.lg, padding: spacing.lg},
  sectionRow: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: spacing.md},
  sectionTitle: {color: colors.text, fontSize: 17, fontWeight: '700'},
  action: {color: colors.primary, fontSize: 13, fontWeight: '600'},
  button: {backgroundColor: colors.primary, minHeight: 50, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center', paddingHorizontal: spacing.xl},
  pressed: {opacity: 0.82},
  buttonText: {color: colors.background, fontSize: 15, fontWeight: '800'},
});