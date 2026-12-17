import {combineReducers, createStore, applyMiddleware, type AnyAction, type Reducer} from 'redux';
import createSagaMiddleware from 'redux-saga';
import AsyncStorage from '@react-native-async-storage/async-storage';

export type AppState = {
  preferences: {soundEnabled: boolean; hapticsEnabled: boolean};
};

const initialPreferences: AppState['preferences'] = {
  soundEnabled: true,
  hapticsEnabled: true,
};

const preferencesReducer: Reducer<AppState['preferences'], AnyAction> = (
  state = initialPreferences,
  action,
) => {
  switch (action.type) {
    case 'preferences/setSound':
      return {...state, soundEnabled: Boolean(action.payload)};
    case 'preferences/setHaptics':
      return {...state, hapticsEnabled: Boolean(action.payload)};
    case 'preferences/restore':
      return {...state, ...action.payload};
    default:
      return state;
  }
};

const rootReducer = combineReducers({preferences: preferencesReducer});
const sagaMiddleware = createSagaMiddleware();

function* rootSaga() {
  // Feature sagas are registered here as Mafia Online modules are implemented.
}

export const store = createStore(rootReducer, applyMiddleware(sagaMiddleware));
sagaMiddleware.run(rootSaga);

const PREFERENCES_KEY = '@mafia-online/preferences';

export async function restorePreferences() {
  try {
    const raw = await AsyncStorage.getItem(PREFERENCES_KEY);
    if (raw) {
      store.dispatch({type: 'preferences/restore', payload: JSON.parse(raw)});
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
