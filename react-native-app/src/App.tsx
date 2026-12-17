import React, {useEffect} from 'react';
import {StatusBar} from 'react-native';
import {GestureHandlerRootView} from 'react-native-gesture-handler';
import {NavigationContainer, DarkTheme} from '@react-navigation/native';
import {createBottomTabNavigator} from '@react-navigation/bottom-tabs';
import {SafeAreaProvider} from 'react-native-safe-area-context';
import {HomeScreen} from './screens/HomeScreen';
import {RoomsScreen} from './screens/RoomsScreen';
import {ProfileScreen} from './screens/ProfileScreen';
import {StoreScreen} from './screens/StoreScreen';
import {SettingsScreen} from './screens/SettingsScreen';
import {colors} from './theme/tokens';
import {Provider} from 'react-redux';
import {store, restorePreferences} from './state/store';

type Tabs = {خانه: undefined; اتاق‌ها: undefined; فروشگاه: undefined; پروفایل: undefined; تنظیمات: undefined};
const Tab = createBottomTabNavigator<Tabs>();

const navigationTheme = {
  ...DarkTheme,
  colors: {...DarkTheme.colors, background: colors.background, card: colors.surface, text: colors.text, border: colors.border, primary: colors.primary},
};

export default function App() {
  useEffect(() => { void restorePreferences(); }, []);
  return <Provider store={store}><GestureHandlerRootView style={{flex: 1}}>
    <SafeAreaProvider>
      <StatusBar barStyle="light-content"/>
      <NavigationContainer theme={navigationTheme}>
        <Tab.Navigator screenOptions={{headerShown: false, tabBarStyle: {backgroundColor: colors.surface, borderTopColor: colors.border, height: 62, paddingTop: 7}, tabBarActiveTintColor: colors.primary, tabBarInactiveTintColor: colors.muted, tabBarLabelStyle: {fontSize: 11, fontWeight: '600'}}}>
          <Tab.Screen name="خانه" component={HomeScreen}/>
          <Tab.Screen name="اتاق‌ها" component={RoomsScreen}/>
          <Tab.Screen name="فروشگاه" component={StoreScreen}/>
          <Tab.Screen name="پروفایل" component={ProfileScreen}/>
          <Tab.Screen name="تنظیمات" component={SettingsScreen}/>
        </Tab.Navigator>
      </NavigationContainer>
    </SafeAreaProvider>
  </GestureHandlerRootView></Provider>;
}
