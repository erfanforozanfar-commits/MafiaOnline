import axios from 'axios';
import AsyncStorage from '@react-native-async-storage/async-storage';

const API_BASE_URL = ''; // Configure only when the Mafia Online API endpoint is finalized.

export const apiClient = axios.create({
  baseURL: API_BASE_URL || undefined,
  timeout: 15000,
  headers: {'Content-Type': 'application/json', Accept: 'application/json'},
});

apiClient.interceptors.request.use(async config => {
  const token = await AsyncStorage.getItem('@mafia-online/access-token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});
