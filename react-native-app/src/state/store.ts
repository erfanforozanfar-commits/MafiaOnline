import {combineReducers, createStore, applyMiddleware, type AnyAction, type Reducer} from 'redux';
import createSagaMiddleware from 'redux-saga';
import AsyncStorage from '@react-native-async-storage/async-storage';

export type Preferences = {
  notificationsEnabled: boolean;
  reduceMotion: boolean;
  compactLayout: boolean;
};
export type AppState = {preferences: Preferences};

const initialPreferences: Preferences = {
  notificationsEnabled: true,
  reduceMotion: false,
  compactLayout: false,
};

const preferencesReducer: Reducer<Preferences, AnyAction> = (state = initialPreferences, action) => {
  switch (action.type) {
    case 'preferences/setNotifications':
      return {...state, notificationsEnabled: Boolean(action.payload)};
    case 'preferences/setReduceMotion':
      return {...state, reduceMotion: Boolean(action.payload)};
    case 'preferences/setCompactLayout':
      return {...state, compactLayout: Boolean(action.payload)};
    case 'preferences/restore':
      return {...state, ...action.payload};
    default:
      return state;
  }
};

const rootReducer = combineReducers({preferences: preferencesReducer});
const sagaMiddleware = createSagaMiddleware();

function* rootSaga() {
  // Register feature sagas here as Mafia Online modules are implemented.
}

export const store = createStore(rootReducer, applyMiddleware(sagaMiddleware));
sagaMiddleware.run(rootSaga);

const PREFERENCES_KEY = '@mafia-online/preferences';

export async function restorePreferences() {
  try {
    const raw = await AsyncStorage.getItem(PREFERENCES_KEY);
    if (!raw) return;
    const saved: unknown = JSON.parse(raw);
    if (saved && typeof saved === 'object') {
      const value = saved as Partial<Preferences>;
      store.dispatch({
        type: 'preferences/restore',
        payload: {
          notificationsEnabled: typeof value.notificationsEnabled === 'boolean' ? value.notificationsEnabled : initialPreferences.notificationsEnabled,
          reduceMotion: typeof value.reduceMotion === 'boolean' ? value.reduceMotion : initialPreferences.reduceMotion,
          compactLayout: typeof value.compactLayout === 'boolean' ? value.compactLayout : initialPreferences.compactLayout,
        },
      });
    }
  } catch {
    // Keep safe defaults if local storage is unavailable or contains invalid data.
  }
}

let persistTimer: ReturnType<typeof setTimeout> | undefined;
store.subscribe(() => {
  if (persistTimer) clearTimeout(persistTimer);
  persistTimer = setTimeout(() => {
    AsyncStorage.setItem(PREFERENCES_KEY, JSON.stringify(store.getState().preferences)).catch(() => undefined);
  }, 250);
});

export type RootState = ReturnType<typeof rootReducer>;
export type AppDispatch = typeof store.dispatch;
