import React from 'react';
import {StatusBar} from 'react-native';
import {GestureHandlerRootView} from 'react-native-gesture-handler';
import {NavigationContainer, DarkTheme} from '@react-navigation/native';
import {createBottomTabNavigator} from '@react-navigation/bottom-tabs';
import {SafeAreaProvider} from 'react-native-safe-area-context';
import {HomeScreen} from './screens/HomeScreen';
import {RoomsScreen} from './screens/RoomsScreen';
import {ProfileScreen} from './screens/ProfileScreen';
import {colors} from './theme/tokens';

type Tabs = {خانه: undefined; اتاق‌ها: undefined; فروشگاه: undefined; پروفایل: undefined};
const Tab = createBottomTabNavigator<Tabs>();

function StoreScreen() {
  const {Screen} = require('./components/Ui') as typeof import('./components/Ui');
  const {Text} = require('react-native') as typeof import('react-native');
  return <Screen><Text style={{color: colors.text, fontSize: 22, textAlign: 'center', marginTop: 48}}>فروشگاه</Text><Text style={{color: colors.muted, fontSize: 13, textAlign: 'center', marginTop: 12}}>انتقال فروشگاه و جوایز تصادفی در مرحله بعد انجام می‌شود.</Text></Screen>;
}

const navigationTheme = {
  ...DarkTheme,
  colors: {...DarkTheme.colors, background: colors.background, card: colors.surface, text: colors.text, border: colors.border, primary: colors.primary},
};

export default function App() {
  return <GestureHandlerRootView style={{flex: 1}}>
    <SafeAreaProvider>
      <StatusBar barStyle="light-content" backgroundColor={colors.background}/>
      <NavigationContainer theme={navigationTheme}>
        <Tab.Navigator screenOptions={{headerShown: false, tabBarStyle: {backgroundColor: colors.surface, borderTopColor: colors.border, height: 62, paddingTop: 7}, tabBarActiveTintColor: colors.primary, tabBarInactiveTintColor: colors.muted, tabBarLabelStyle: {fontSize: 11, fontWeight: '600'}}}>
          <Tab.Screen name="خانه" component={HomeScreen}/>
          <Tab.Screen name="اتاق‌ها" component={RoomsScreen}/>
          <Tab.Screen name="فروشگاه" component={StoreScreen}/>
          <Tab.Screen name="پروفایل" component={ProfileScreen}/>
        </Tab.Navigator>
      </NavigationContainer>
    </SafeAreaProvider>
  </GestureHandlerRootView>;
}
