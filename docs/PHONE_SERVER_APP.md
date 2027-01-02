# Put your server in the A-29B phone

Any DCS server can have its own app in the A-29B phone. You give your **name**, your **icon** and the address of your **API**.
The API sends data, and the phone shows it. The pages are the same for every server and can't be changed.

| Tab | What it shows |
|---|---|
| Home | Players online, zones of each side, the first missions, the next event, the next restart |
| Map | Zones and missions |
| Missions | List with the reward. Each one has its text, distance, bearing and a button that flies to it |
| Events | List with the time left |
| Pilot | Name, rank and credits |

A tab without data isn't shown.

## 1. The file in your mission

Put `phone/server.lua` inside the `.miz` (a `.miz` is a zip):

```lua
server = {
    name = "My Server",
    url = "https://api.example.com/phone",
    token = "abc123",
}
```

- `name`: its first word goes under the icon.
- `url`: `https`, the name of a site (not an IP, no port), at most 40 letters, then a path with letters, digits and `/ . _ -`.
- `token`: optional, up to 400 letters, digits and `. _ -`. It is sent back to you, for example to know which mission asks.
  **It is not a secret:** every player downloads the mission.

Without a good `name` and `url`, the phone has no app for your server.

**Your icon:** without one, the phone shows the first letter of your name. To use your logo, open `docs/phone-icon.html` in a browser, choose the
picture and paste the text it gives inside `server = { }`. It is a drawing of 32 lines with 32 letters, at most 16 colours. If anything in it is wrong, the phone shows the letter.

## 2. The data of your API

Answer `200` with this JSON, up to 512 KB. Only `v` is required: leave out what you don't have.

```json
{
    "v": 1,
    "players": 18,
    "max_players": 30,
    "restart": 1798740000,
    "zones": [
        {"name": "Senaki", "side": "blue", "lat": 42.24, "lon": 42.05},
        {"name": "Sukhumi", "side": "red", "lat": 42.86, "lon": 41.13}
    ],
    "missions": [
        {"name": "CAS Zugdidi", "text": "Help the troops north of the town.", "reward": "1500 cr", "lat": 42.51, "lon": 41.87}
    ],
    "events": [
        {"name": "Night Strike", "text": "Two flights of four.", "starts": 1798750800}
    ],
    "pilot": {"name": "Condor", "rank": "Captain", "credits": 48200}
}
```

- `side`: `blue`, `red` or `neutral`.
- `restart` and `starts`: Unix time, in seconds.
- `pilot`: the phone sends nothing about the player. Send it only if you know who asks, for example by the IP address.
- Any text can be in two languages: `{"en": "Rescue", "pt": "Resgate"}`.
- At most 200 points on the map, 40 missions, 10 events and 900 letters in a `text`. Aim at 20 letters for a name and 12 for a reward: what doesn't fit is cut.
- What the phone doesn't know is ignored.

## 3. How the phone asks

It connects when the pilot opens your app. Nothing is asked before that, nor while the phone is on its shelf.

**The request:** `GET`, with `X-Phone-Token` (your token), `X-Phone-Client: a29b/1.0`, `Accept-Encoding: gzip` and `If-None-Match`.
Redirects are not followed.

**The answer:** the header `X-Next` says in how many seconds the phone asks again, from 10 to 100. `ETag` and `304` work.
Without a new answer for 120 s, the old data is taken away. The app then keeps working with what the pilot has in the aircraft: a map with the airfields and the own flight plan.

| Other answers | The phone |
|---|---|
| `401` | Says that it isn't available, and stops asking |
| `403` | Says that it is turned off, and asks again after 10 minutes |
| `426` | Says that the mod needs an update, and stops asking |
| Anything else | Tries again after `Retry-After`, or 10, 20, 40, then 60 s |

## Fair play

Every player who has the address can read what you send. Never send what the other side must not know.
