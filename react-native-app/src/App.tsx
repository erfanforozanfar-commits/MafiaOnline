import React from 'react';
import {SafeAreaView, StatusBar, StyleSheet, Text, View} from 'react-native';

export default function App() {
  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar barStyle="light-content" backgroundColor="#090A10" />
      <View style={styles.container}>
        <Text style={styles.title}>Mafia Online</Text>
        <Text style={styles.subtitle}>آزمایش اجرای React Native</Text>
        <Text style={styles.status}>اگر این صفحه را می‌بینی، هسته پایه برنامه اجرا شده است.</Text>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: {flex: 1, backgroundColor: '#090A10'},
  container: {flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24},
  title: {color: '#D6AE55', fontSize: 28, fontWeight: '700', marginBottom: 16},
  subtitle: {color: '#FFFFFF', fontSize: 19, marginBottom: 12},
  status: {color: '#B8B8C2', fontSize: 14, textAlign: 'center', lineHeight: 24},
});
