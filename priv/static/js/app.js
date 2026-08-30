/* TeamChat — Single-Page Application */
(function () {
  'use strict';

  // ── State ──────────────────────────────────────────────────────────

  const state = {
    token: localStorage.getItem('teamchat_token'),
    user: JSON.parse(localStorage.getItem('teamchat_user') || 'null'),
    currentView: 'channels', // 'login' | 'channels' | 'chat'
    channels: [],
    currentChannel: null,
    messages: [],
    members: [],
    presence: {}, // { userId: { metas: [...] } }
    socket: null,
    channelSocket: null,
    _socketAuthed: false,
    _lastSeq: null
  };

  // ── API Client ─────────────────────────────────────────────────────

  const API_BASE = '';

  async function api(path, options = {}) {
    const headers = { 'Content-Type': 'application/json' };
    if (state.token) headers['Authorization'] = 'Bearer ' + state.token;

    const res = await fetch(API_BASE + path, {
      ...options,
      headers: { ...headers, ...options.headers }
    });

    if (res.status === 401) {
      logout();
      throw new Error('Session expired');
    }

    return res;
  }

  // ── Auth ───────────────────────────────────────────────────────────

  async function register(email, username, password) {
    const res = await api('/api/auth/register', {
      method: 'POST',
      body: JSON.stringify({ email, username, password })
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'Registration failed');
    return data;
  }

  async function login(email, password) {
    const res = await api('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({ email, password })
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'Login failed');
    return data;
  }

  function setAuth(token, user) {
    state.token = token;
    state.user = user;
    localStorage.setItem('teamchat_token', token);
    localStorage.setItem('teamchat_user', JSON.stringify(user));
  }

  function logout() {
    state.token = null;
    state.user = null;
    localStorage.removeItem('teamchat_token');
    localStorage.removeItem('teamchat_user');
    disconnectSocket();
    state.currentView = 'login';
    state.channels = [];
    state.messages = [];
    state.currentChannel = null;
    render();
  }

  // ── WebSocket ──────────────────────────────────────────────────────

  function connectSocket() {
    if (!state.token) return;

    const proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
    const wsUrl = proto + '//' + location.host + '/socket';

    state.socket = new WebSocket(wsUrl);

    state.socket.onopen = function () {
      state._socketAuthed = false;
      authenticateSocket();
      console.log('WebSocket connected');
    };

    state.socket.onclose = function () {
      console.log('WebSocket disconnected');
      state.channelSocket = null;
      // Auto-reconnect after 2s
      setTimeout(function () {
        if (state.token) connectSocket();
      }, 2000);
    };

    state.socket.onerror = function (err) {
      console.error('WebSocket error', err);
    };
  }

  function authenticateSocket() {
    if (!state.socket || state.socket.readyState !== WebSocket.OPEN) return;

    var ref = String(Date.now());
    var authMsg = JSON.stringify([
      ref,
      String(ref + 1),
      "auth",
      "phx_join",
      { token: state.token }
    ]);
    state.socket.send(authMsg);
  }

  function joinChannel(channelId) {
    if (!state.socket || state.socket.readyState !== WebSocket.OPEN) return;

    // Phoenix Channels protocol over raw WebSocket
    const ref = String(Date.now());

    // Join the channel topic
    const joinMsg = JSON.stringify([
      ref,
      String(ref + 1),
      'channel:' + channelId,
      'phx_join',
      {}
    ]);

    state.socket.send(joinMsg);

    // Store the channel ref for message handling
    state._channelRef = ref;
    state._channelId = channelId;
    state.channelSocket = { ref: ref, channelId: channelId };
  }

  function leaveChannelSocket() {
    if (!state.socket || !state.channelSocket) return;

    const leaveMsg = JSON.stringify([
      state.channelSocket.ref,
      String(Date.now()),
      'channel:' + state.channelSocket.channelId,
      'phx_leave',
      {}
    ]);
    state.socket.send(leaveMsg);
    state.channelSocket = null;
    state._channelRef = null;
  }

  function sendMessageSocket(body) {
    if (!state.socket || !state.channelSocket) return;

    const ref = String(Date.now());
    const msg = JSON.stringify([
      state.channelSocket.ref,
      ref,
      'channel:' + state.channelSocket.channelId,
      'new_message',
      { body: body }
    ]);
    state.socket.send(msg);
  }

  function disconnectSocket() {
    if (state.channelSocket) leaveChannelSocket();
    if (state.socket) {
      state.socket.onclose = null;
      state.socket.close();
      state.socket = null;
    }
  }

  // Handle incoming Phoenix Channel messages
  function handleSocketMessage(event) {
    try {
      const [joinRef, ref, topic, eventName, payload] = JSON.parse(event.data);

      if (eventName === 'phx_reply' && payload.status === 'ok') {
        console.log('Joined channel:', topic);
      }

      if (eventName === 'new_message') {
        if (payload.seq) state._lastSeq = Math.max(state._lastSeq || 0, payload.seq);
        state.messages.push(payload);
        if (state.currentView === 'chat') {
          renderMessages();
          scrollToBottom();
        }
      }

      if (eventName === 'presence_state') {
        state.presence = payload;
        if (state.currentView === 'chat') renderMemberPanel();
      }

      if (eventName === 'presence_diff') {
        // Apply presence diff
        const { joins, leaves } = payload;
        if (joins) {
          for (const [key, meta] of Object.entries(joins)) {
            state.presence[key] = meta;
          }
        }
        if (leaves) {
          for (const key of Object.keys(leaves)) {
            delete state.presence[key];
          }
        }
        if (state.currentView === 'chat') renderMemberPanel();
      }

    } catch (e) {
      // Not JSON or not a Phoenix message
    }
  }

  function scrollToBottom() {
    var el = document.getElementById('chat-messages');
    if (el) el.scrollTop = el.scrollHeight;
  }

  // ── Rendering ──────────────────────────────────────────────────────

  function render() {
    if (!state.token || !state.user) {
      renderLogin();
    } else {
      if (state.socket && state.socket.onmessage === null) {
        state.socket.onmessage = handleSocketMessage;
      }
      if (state.currentView === 'chat' && state.currentChannel) {
        renderChat();
      } else {
        renderChannelList();
      }
    }
  }

  function renderLogin() {
    state.currentView = 'login';
    var app = document.getElementById('app');
    app.innerHTML = [
      '<div class="auth-screen">',
        '<div class="auth-card">',
          '<h1>TeamChat</h1>',
          '<p class="subtitle">Sign in to your team workspace</p>',
          '<div id="auth-error" class="error-msg hidden"></div>',
          '<form id="login-form">',
            '<div class="form-group">',
              '<label for="email">Email</label>',
              '<input id="email" type="email" placeholder="you@company.com" autocomplete="email" required>',
            '</div>',
            '<div class="form-group">',
              '<label for="password">Password</label>',
              '<input id="password" type="password" placeholder="Your password" autocomplete="current-password" required>',
            '</div>',
            '<button type="submit" class="btn btn-primary">Sign in</button>',
          '</form>',
          '<p class="toggle-link">New here? <a id="show-register">Create an account</a></p>',
          '<p class="demo-hint">Demo: <code>cenius@cenius.ai</code> / <code>cenius</code></p>',
        '</div>',
      '</div>'
    ].join('');

    document.getElementById('login-form').onsubmit = handleLogin;
    document.getElementById('show-register').onclick = function () {
      renderRegister();
    };
  }

  function renderRegister() {
    state.currentView = 'login';
    var app = document.getElementById('app');
    app.innerHTML = [
      '<div class="auth-screen">',
        '<div class="auth-card">',
          '<h1>Join TeamChat</h1>',
          '<p class="subtitle">Create your account</p>',
          '<div id="auth-error" class="error-msg hidden"></div>',
          '<form id="register-form">',
            '<div class="form-group">',
              '<label for="username">Username</label>',
              '<input id="username" type="text" placeholder="jane" autocomplete="username" required minlength="3" maxlength="30">',
            '</div>',
            '<div class="form-group">',
              '<label for="email">Email</label>',
              '<input id="email" type="email" placeholder="you@company.com" autocomplete="email" required>',
            '</div>',
            '<div class="form-group">',
              '<label for="password">Password</label>',
              '<input id="password" type="password" placeholder="Min 6 characters" autocomplete="new-password" required minlength="6">',
            '</div>',
            '<button type="submit" class="btn btn-primary">Create account</button>',
          '</form>',
          '<p class="toggle-link">Already have an account? <a id="show-login">Sign in</a></p>',
        '</div>',
      '</div>'
    ].join('');

    document.getElementById('register-form').onsubmit = handleRegister;
    document.getElementById('show-login').onclick = function () {
      renderLogin();
    };
  }

  async function handleLogin(e) {
    e.preventDefault();
    var email = document.getElementById('email').value;
    var password = document.getElementById('password').value;
    var errorEl = document.getElementById('auth-error');

    try {
      var data = await login(email, password);
      setAuth(data.token, data.user);
      errorEl.classList.add('hidden');
      state.currentView = 'channels';
      connectSocket();
      loadChannels();
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.classList.remove('hidden');
    }
  }

  async function handleRegister(e) {
    e.preventDefault();
    var username = document.getElementById('username').value;
    var email = document.getElementById('email').value;
    var password = document.getElementById('password').value;
    var errorEl = document.getElementById('auth-error');

    try {
      var data = await register(email, username, password);
      setAuth(data.token, data.user);
      errorEl.classList.add('hidden');
      state.currentView = 'channels';
      connectSocket();
      loadChannels();
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.classList.remove('hidden');
    }
  }

  // ── Channel List ────────────────────────────────────────────────────

  async function loadChannels() {
    try {
      var res = await api('/api/channels?all=true');
      state.channels = await res.json();
      state.currentView = 'channels';
      render();
    } catch (err) {
      console.error('Failed to load channels', err);
    }
  }

  function renderChannelList() {
    state.currentView = 'channels';
    var app = document.getElementById('app');

    var joined = state.channels.filter(function (c) { return c.joined; });
    var available = state.channels.filter(function (c) { return !c.joined; });

    var html = '<div class="app-shell">';
    html += '<div class="app-header">';
    html += '<h2>Channels</h2>';
    html += '<div class="header-actions">';
    html += '<button id="btn-create-channel" class="btn btn-ghost btn-sm">+ New</button>';
    html += '</div>';
    html += '</div>';
    html += '<div class="app-content">';
    html += '<div class="channel-list" id="channel-list">';

    if (joined.length > 0) {
      html += '<div class="section-title">Your Channels</div>';
      joined.forEach(function (c) {
        html += renderChannelItem(c);
      });
    }

    if (available.length > 0) {
      html += '<div class="section-title">Discover</div>';
      available.forEach(function (c) {
        html += renderChannelItem(c);
      });
    }

    html += '</div></div>';
    html += renderBottomNav('channels');
    html += '</div>';

    app.innerHTML = html;

    document.getElementById('btn-create-channel').onclick = showCreateChannelModal;

    // Attach click handlers to channel items
    var items = document.querySelectorAll('.channel-item');
    items.forEach(function (item) {
      item.onclick = function (e) {
        // Don't navigate if clicking the join button
        if (e.target.classList.contains('btn')) return;
        var channelId = item.getAttribute('data-id');
        openChannel(channelId);
      };
    });

    // Join button handlers
    var joinBtns = document.querySelectorAll('.btn-join-channel');
    joinBtns.forEach(function (btn) {
      btn.onclick = function (e) {
        e.stopPropagation();
        var channelId = btn.getAttribute('data-channel-id');
        handleJoin(channelId);
      };
    });

    // Leave button handlers
    var leaveBtns = document.querySelectorAll('.btn-leave-channel');
    leaveBtns.forEach(function (btn) {
      btn.onclick = function (e) {
        e.stopPropagation();
        var channelId = btn.getAttribute('data-channel-id');
        handleLeave(channelId);
      };
    });
  }

  function renderChannelItem(c) {
    var initial = c.name.charAt(0).toUpperCase();
    var actions = '';
    if (c.joined) {
      actions = '<button class="btn btn-ghost btn-sm btn-leave-channel" data-channel-id="' + c.id + '">Leave</button>';
    } else {
      actions = '<button class="btn btn-primary btn-sm btn-join-channel" data-channel-id="' + c.id + '">Join</button>';
    }
    return [
      '<div class="channel-item" data-id="' + c.id + '">',
        '<div class="channel-info">',
          '<div class="channel-icon">' + initial + '</div>',
          '<div>',
            '<div class="channel-name">#' + c.name + '</div>',
          '</div>',
        '</div>',
        actions,
      '</div>'
    ].join('');
  }

  async function handleJoin(channelId) {
    try {
      await api('/api/channels/' + channelId + '/join', { method: 'POST' });
      loadChannels();
    } catch (err) {
      console.error('Failed to join channel', err);
    }
  }

  async function handleLeave(channelId) {
    try {
      await api('/api/channels/' + channelId + '/leave', { method: 'DELETE' });
      loadChannels();
    } catch (err) {
      console.error('Failed to leave channel', err);
    }
  }

  function showCreateChannelModal() {
    var overlay = document.createElement('div');
    overlay.className = 'modal-overlay';
    overlay.id = 'modal-overlay';
    overlay.innerHTML = [
      '<div class="modal">',
        '<h3>New Channel</h3>',
        '<div id="modal-error" class="error-msg hidden"></div>',
        '<div class="form-group">',
          '<label for="channel-name">Channel name</label>',
          '<input id="channel-name" type="text" placeholder="e.g. marketing" maxlength="50">',
        '</div>',
        '<div class="modal-actions">',
          '<button id="btn-cancel-modal" class="btn btn-ghost">Cancel</button>',
          '<button id="btn-submit-modal" class="btn btn-primary">Create</button>',
        '</div>',
      '</div>'
    ].join('');
    document.body.appendChild(overlay);

    document.getElementById('btn-cancel-modal').onclick = function () { overlay.remove(); };
    document.getElementById('btn-submit-modal').onclick = handleCreateChannel;
    document.getElementById('channel-name').focus();

    overlay.onclick = function (e) {
      if (e.target === overlay) overlay.remove();
    };
  }

  async function handleCreateChannel() {
    var name = document.getElementById('channel-name').value.trim();
    var errorEl = document.getElementById('modal-error');
    if (!name) return;

    try {
      var res = await api('/api/channels', {
        method: 'POST',
        body: JSON.stringify({ name: name })
      });
      if (res.ok) {
        document.getElementById('modal-overlay').remove();
        loadChannels();
      } else {
        var data = await res.json();
        errorEl.textContent = data.error || 'Failed to create channel';
        errorEl.classList.remove('hidden');
      }
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.classList.remove('hidden');
    }
  }

  // ── Chat View ───────────────────────────────────────────────────────

  async function openChannel(channelId) {
    try {
      var res = await api('/api/channels/' + channelId);
      state.currentChannel = await res.json();
      state.messages = [];
      state.currentView = 'chat';

      // Load messages
      var msgRes = await api('/api/channels/' + channelId + '/messages');
      state.messages = await msgRes.json();
      if (state.messages.length > 0) { var last = state.messages[state.messages.length - 1]; if (last.seq) state._lastSeq = last.seq; }

      // Switch WebSocket channel
      leaveChannelSocket();
      joinChannel(channelId);

      render();
      scrollToBottom();
    } catch (err) {
      console.error('Failed to open channel', err);
    }
  }

  function renderChat() {
    var app = document.getElementById('app');
    var ch = state.currentChannel;
    var memberCount = ch.members ? ch.members.length : 0;
    var onlineCount = Object.keys(state.presence).length;

    app.innerHTML = [
      '<div class="chat-screen">',
        '<div class="chat-header">',
          '<button class="back-btn" id="btn-back">←</button>',
          '<div class="channel-title">#' + ch.name + '</div>',
          '<button class="btn btn-ghost btn-sm" id="btn-members" style="margin-left:auto;">' + memberCount + ' members</button>',
        '</div>',
        '<div class="chat-messages" id="chat-messages">',
          renderMessagesHTML(),
        '</div>',
        '<div class="chat-composer">',
          '<input id="message-input" type="text" placeholder="Message #' + ch.name + '" autocomplete="off">',
          '<button id="btn-send" disabled>↑</button>',
        '</div>',
      '</div>',
      // Member panel
      '<div class="member-panel-overlay" id="member-panel-overlay"></div>',
      '<div class="member-panel" id="member-panel">',
        '<div class="member-panel-header">',
          '<h3>Members</h3>',
          '<button id="btn-close-members">✕</button>',
        '</div>',
        '<div class="member-panel-list" id="member-panel-list">',
          renderMemberListHTML(),
        '</div>',
      '</div>'
    ].join('');

    document.getElementById('btn-back').onclick = function () {
      leaveChannelSocket();
      state.currentView = 'channels';
      state.currentChannel = null;
      renderChannelList();
    };

    document.getElementById('btn-members').onclick = toggleMemberPanel;
    document.getElementById('btn-close-members').onclick = closeMemberPanel;
    document.getElementById('member-panel-overlay').onclick = closeMemberPanel;

    var input = document.getElementById('message-input');
    var btn = document.getElementById('btn-send');

    input.oninput = function () {
      btn.disabled = !input.value.trim();
    };

    input.onkeydown = function (e) {
      if (e.key === 'Enter' && input.value.trim()) {
        handleSendMessage(input.value.trim());
        input.value = '';
        btn.disabled = true;
      }
    };

    btn.onclick = function () {
      if (input.value.trim()) {
        handleSendMessage(input.value.trim());
        input.value = '';
        btn.disabled = true;
      }
    };

    input.focus();
    scrollToBottom();
  }

  function renderMessagesHTML() {
    if (state.messages.length === 0) {
      return '<div class="empty-state"><p>No messages yet. Start the conversation!</p></div>';
    }

    return state.messages.map(function (msg) {
      var username = msg.user ? msg.user.username : 'unknown';
      var initial = username.charAt(0).toUpperCase();
      var time = formatTime(msg.inserted_at);
      return [
        '<div class="message">',
          '<div class="message-avatar">' + initial + '</div>',
          '<div class="message-content">',
            '<div class="message-header">',
              '<span class="message-username">' + escapeHtml(username) + '</span>',
              '<span class="message-time">' + time + '</span>',
            '</div>',
            '<div class="message-body">' + escapeHtml(msg.body) + '</div>',
          '</div>',
        '</div>'
      ].join('');
    }).join('');
  }

  function renderMessages() {
    var container = document.getElementById('chat-messages');
    if (container) {
      container.innerHTML = renderMessagesHTML();
    }
  }

  function renderMemberListHTML() {
    var ch = state.currentChannel;
    if (!ch || !ch.members) return '';

    return ch.members.map(function (m) {
      var online = state.presence && state.presence[m.id];
      var dotClass = online ? 'online' : 'offline';
      return [
        '<div class="member-item">',
          '<div class="presence-dot ' + dotClass + '"></div>',
          '<span class="member-name">' + escapeHtml(m.username) + '</span>',
        '</div>'
      ].join('');
    }).join('');
  }

  function renderMemberPanel() {
    var list = document.getElementById('member-panel-list');
    if (list) {
      list.innerHTML = renderMemberListHTML();
    }
    var count = document.querySelector('.member-count');
    // Update member count in header if present
  }

  function toggleMemberPanel() {
    document.getElementById('member-panel').classList.toggle('open');
    document.getElementById('member-panel-overlay').classList.toggle('open');
  }

  function closeMemberPanel() {
    document.getElementById('member-panel').classList.remove('open');
    document.getElementById('member-panel-overlay').classList.remove('open');
  }

  async function handleSendMessage(body) {
    try {
      var res = await api('/api/channels/' + state.currentChannel.id + '/messages', {
        method: 'POST',
        body: JSON.stringify({ body: body })
      });
      if (res.ok) {
        // Message will arrive via WebSocket too; avoid duplicates
        // We already added optimistically via the WS handler
      }
    } catch (err) {
      console.error('Failed to send message', err);
    }
  }

  // ── Bottom Nav ──────────────────────────────────────────────────────

  function renderBottomNav(active) {
    return [
      '<nav class="bottom-nav">',
        '<button class="nav-item' + (active === 'channels' ? ' active' : '') + '" id="nav-channels">',
          '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>',
          'Channels',
        '</button>',
        '<button class="nav-item" id="nav-logout">',
          '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>',
          'Logout',
        '</button>',
      '</nav>'
    ].join('');
  }

  // ── Helpers ─────────────────────────────────────────────────────────

  function formatTime(isoStr) {
    if (!isoStr) return '';
    var d = new Date(isoStr);
    var now = new Date();
    var h = d.getHours().toString().padStart(2, '0');
    var m = d.getMinutes().toString().padStart(2, '0');

    if (d.toDateString() === now.toDateString()) {
      return h + ':' + m;
    }
    var months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[d.getMonth()] + ' ' + d.getDate() + ' ' + h + ':' + m;
  }

  function escapeHtml(str) {
    var div = document.createElement('div');
    div.appendChild(document.createTextNode(str));
    return div.innerHTML;
  }

  // ── Init ────────────────────────────────────────────────────────────

  function init() {
    if (state.token && state.user) {
      state.currentView = 'channels';
      connectSocket();
      if (state.socket) {
        state.socket.onmessage = handleSocketMessage;
      }
      loadChannels();
    } else {
      renderLogin();
    }
  }

  // Wire up socket message handler after socket is created
  var origConnectSocket = connectSocket;
  connectSocket = function () {
    origConnectSocket();
    if (state.socket) {
      var origOnOpen = state.socket.onopen;
      state.socket.onopen = function () {
      state._socketAuthed = false;
      authenticateSocket();
        state.socket.onmessage = handleSocketMessage;
        if (state.channelSocket) {
          // Re-join channel after reconnect
          var chId = state.channelSocket.channelId;
          joinChannel(chId);
          // Reload messages
          var url = '/api/channels/' + chId + '/messages'; if (state._lastSeq) url += '?after_seq=' + state._lastSeq;
          api(url).then(function (res) {
            return res.json();
          }).then(function (msgs) {
            if (msgs.length > 0) { for (var i = 0; i < msgs.length; i++) { var dup = false; for (var j = 0; j < state.messages.length; j++) { if (state.messages[j].id === msgs[i].id) { dup = true; break; } } if (!dup) state.messages.push(msgs[i]); } var last = msgs[msgs.length - 1]; if (last.seq) state._lastSeq = last.seq; }
            if (state.currentView === 'chat') render();
          }).catch(function () {});
        }
        if (origOnOpen) origOnOpen();
      };
    }
  };

  // Start the app
  init();
})();
