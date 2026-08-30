# TeamChat seeds — idempotent; safe to run multiple times.

import Ecto.Query

alias TeamChat.Repo
alias TeamChat.Accounts
alias TeamChat.Accounts.User
alias TeamChat.Chat
alias TeamChat.Chat.Channel

# ── Demo Users ────────────────────────────────────────────────────────

users = [
  %{email: "cenius@cenius.ai", username: "cenius", password: "cenius"},
  %{email: "alex.chen@teamchat.dev", username: "alexchen", password: "password123"},
  %{email: "jordan.taylor@teamchat.dev", username: "jordan", password: "password123"},
  %{email: "sam.rivera@teamchat.dev", username: "samrivera", password: "password123"},
  %{email: "morgan.kim@teamchat.dev", username: "morgankim", password: "password123"}
]

created_users =
  Enum.map(users, fn attrs ->
    case Repo.get_by(User, email: attrs.email) do
      nil ->
        {:ok, user} = Accounts.register_user(attrs)
        user

      existing ->
        existing
    end
  end)

[cenius, alex, jordan, sam, morgan] = created_users

# ── Channels ───────────────────────────────────────────────────────────

channel_names = [
  "general",
  "engineering",
  "design",
  "product",
  "random",
  "announcements"
]

created_channels =
  Enum.map(channel_names, fn name ->
    case Repo.get_by(Channel, name: name) do
      nil ->
        {:ok, channel} = Chat.create_channel(%{"name" => name}, cenius.id)
        channel

      existing ->
        existing
    end
  end)

[general, engineering, design, product, random, announcements] = created_channels

# ── Memberships ────────────────────────────────────────────────────────

# cenius is already a member of all channels (auto-joined on create)
# Add other users to various channels

membership_map = %{
  alex.id => [general.id, engineering.id, random.id, announcements.id],
  jordan.id => [general.id, design.id, product.id, random.id],
  sam.id => [general.id, engineering.id, product.id, announcements.id],
  morgan.id => [general.id, design.id, engineering.id, random.id, announcements.id]
}

Enum.each(membership_map, fn {user_id, channel_ids} ->
  Enum.each(channel_ids, fn channel_id ->
    Chat.join_channel(channel_id, user_id)
  end)
end)

# ── Seed Messages ──────────────────────────────────────────────────────

# Only seed messages if none exist for general channel
existing_messages =
  Repo.aggregate(
    from(m in TeamChat.Chat.Message, where: m.channel_id == ^general.id),
    :count
  )

if existing_messages == 0 do
  messages = [
    # general channel
    {general.id, alex.id, "Hey everyone! Excited to be on the new team chat platform. How is everyone finding it so far?"},
    {general.id, jordan.id, "It's great! The real-time messaging feels really snappy. Way better than what we had before."},
    {general.id, sam.id, "Agreed! I just joined the engineering channel too. The setup was super smooth."},
    {general.id, morgan.id, "Has anyone checked out the design channel? I posted some mockups there earlier."},
    {general.id, alex.id, "Not yet, but I'll take a look! @morgankim what project are you working on?"},
    {general.id, morgan.id, "We're redesigning the dashboard. Fresh look for Q3."},
    {general.id, jordan.id, "Can't wait to see it. The current dashboard works but could use some love."},
    {general.id, cenius.id, "Welcome everyone! Let's make this a great space for collaboration. Remember to join the channels relevant to your work."},

    # engineering channel
    {engineering.id, alex.id, "Alright engineers — what's the priority for this sprint?"},
    {engineering.id, sam.id, "I'm working on the API performance improvements. Seeing some slow queries on the messages endpoint."},
    {engineering.id, morgan.id, "I can help investigate that. Which queries are slow?"},
    {engineering.id, sam.id, "The paginated message list when there are 10k+ messages. I think we need to add a composite index."},
    {engineering.id, alex.id, "Good catch. Also, has anyone reviewed the PR for the WebSocket reconnection logic?"},
    {engineering.id, cenius.id, "I looked at it last night. Left a few comments but overall looks solid. Ship it after the fixes."},
    {engineering.id, sam.id, "Will do. I'll push the updates this afternoon."},
    {engineering.id, morgan.id, "By the way, I set up the staging environment with the new database optimizations. Load test results look promising."},

    # design channel
    {design.id, jordan.id, "Posted v2 of the channel list redesign. Feedback welcome!"},
    {design.id, morgan.id, "I like the direction! The compact density works well for power users."},
    {design.id, jordan.id, "Thanks! Yeah, I wanted to keep it information-dense without feeling cluttered."},
    {design.id, morgan.id, "One thought — maybe add a subtle indicator for channels with unread messages?"},
    {design.id, jordan.id, "Great idea. I'll mock that up."},
    {design.id, cenius.id, "The dark theme is looking really polished. Nice work on the color palette."},

    # product channel
    {product.id, jordan.id, "Q3 roadmap draft is ready for review. Added the real-time presence feature as P2."},
    {product.id, sam.id, "Looks good. Real-time presence will be a nice quality-of-life improvement."},
    {product.id, alex.id, "Should we prioritize presence over the message search feature?"},
    {product.id, jordan.id, "I think so. Presence is more visible and users have been asking for it."},
    {product.id, cenius.id, "Agreed. Let's aim to ship presence by end of month."},

    # random channel
    {random.id, morgan.id, "Anyone else excited about the tech conference next month?"},
    {random.id, alex.id, "Yes! I'm giving a talk on Elixir patterns. Anyone else attending?"},
    {random.id, jordan.id, "I'll be there! We should do a team dinner one evening."},
    {random.id, sam.id, "Count me in. There's a great ramen place near the venue."},
    {random.id, cenius.id, "Sounds like a plan. I'll book something for Thursday night."},

    # announcements channel
    {announcements.id, cenius.id, "🎉 Welcome to TeamChat! This is our new official communication platform."},
    {announcements.id, cenius.id, "Please use channels for team discussions. Join the channels relevant to your work."},
    {announcements.id, cenius.id, "The engineering channel is for technical discussions, design for UI/UX, and product for roadmap and features."},
    {announcements.id, cenius.id, "If you have any feedback about the platform itself, drop it in general. We're iterating fast!"}
  ]

  Enum.each(messages, fn {channel_id, user_id, body} ->
    Chat.create_message(channel_id, user_id, body)
  end)
end

IO.puts("Seeds complete: #{length(created_users)} users, #{length(created_channels)} channels created.")
