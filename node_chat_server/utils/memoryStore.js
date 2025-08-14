// utils/memoryStore.js

const users = []; // { username, password }
const sockets = {}; // { username: ws }

function addUser(username, password) {
  if (users.find((u) => u.username === username)) return false;
  users.push({ username, password });
  return true;
}

function authenticate(username, password) {
  return users.find((u) => u.username === username && u.password === password);
}

function getUserCount() {
  return users.length;
}

function getAllUsers() {
  return users;
}

module.exports = {
  addUser,
  authenticate,
  getUserCount,
  getAllUsers,
  sockets,
};
