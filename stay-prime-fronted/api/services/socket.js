import { io } from 'socket.io-client';
import config from '../../config/env';
import Cookies from 'js-cookie';

let socket = null;
let currentToken = null;

export const initSocket = () => {
  const token = Cookies.get('token') || localStorage.getItem('token');

  if (socket) {
    if (currentToken !== token) {
      socket.disconnect();
      socket = null;
    } else {
      if (!socket.connected) {
        socket.connect();
      }
      return socket;
    }
  }

  currentToken = token;
  const baseUrl = config.apiUrl.replace('/api/v1', ''); // Get base domain without API path

  socket = io(baseUrl, {
    auth: {
      token: token
    },
    withCredentials: true,
    transports: ['websocket', 'polling']
  });

  socket.on('connect', () => {
    console.log('Socket connected:', socket.id);
  });

  socket.on('disconnect', () => {
    console.log('Socket disconnected');
  });

  return socket;
};

export const getSocket = () => {
  return initSocket();
};

export const disconnectSocket = () => {
  if (socket) {
    socket.disconnect();
    socket = null;
    currentToken = null;
  }
};
