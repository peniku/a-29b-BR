#include <windows.h>
#include <winhttp.h>
#include <charconv>
#include <cstring>
#include <string>

namespace {

constexpr wchar_t CLIENT[] = L"X-Phone-Client: a29b/1.0\r\n";
constexpr std::size_t MAX_BODY = 512 * 1024;
constexpr int MAX_DEPTH = 16;

struct lua_State;
struct {
    int (*checkstack)(lua_State*, int);
    void (*createtable)(lua_State*, int, int);
    int (*gettop)(lua_State*);
    void (*pushboolean)(lua_State*, int);
    void (*pushlstring)(lua_State*, const char*, std::size_t);
    void (*pushnil)(lua_State*);
    void (*pushnumber)(lua_State*, double);
    void (*rawset)(lua_State*, int);
    void (*rawseti)(lua_State*, int, int);
    void (*settop)(lua_State*, int);
    const char* (*tolstring)(lua_State*, int, std::size_t*);
} lua;

bool find_lua()
{
    HMODULE module = GetModuleHandleW(L"lua.dll");
    auto find = [module](auto& function, const char* name) {
        function = module ? reinterpret_cast<std::decay_t<decltype(function)>>(reinterpret_cast<void*>(GetProcAddress(module, name))) : nullptr;
        return function != nullptr;
    };
    return find(lua.checkstack, "lua_checkstack") && find(lua.createtable, "lua_createtable") && find(lua.gettop, "lua_gettop") &&
        find(lua.pushboolean, "lua_pushboolean") && find(lua.pushlstring, "lua_pushlstring") && find(lua.pushnil, "lua_pushnil") &&
        find(lua.pushnumber, "lua_pushnumber") && find(lua.rawset, "lua_rawset") && find(lua.rawseti, "lua_rawseti") &&
        find(lua.settop, "lua_settop") && find(lua.tolstring, "lua_tolstring");
}

struct Json {
    lua_State* state;
    const char* at;
    const char* end;

    void space() { while (at < end && std::strchr(" \t\r\n", *at) && *at) at++; }
    bool take(char letter)
    {
        space();
        if (at >= end || *at != letter) return false;
        at++;
        return true;
    }
    bool word(const char* text)
    {
        std::size_t length = std::strlen(text);
        if (static_cast<std::size_t>(end - at) < length || std::memcmp(at, text, length)) return false;
        at += length;
        return true;
    }
    bool hex4(unsigned& code)
    {
        if (end - at < 4) return false;
        auto result = std::from_chars(at, at + 4, code, 16);
        if (result.ec != std::errc() || result.ptr != at + 4) return false;
        at += 4;
        return true;
    }
    bool string()
    {
        if (!take('"')) return false;
        std::string text;
        while (at < end && *at != '"') {
            char letter = *at++;
            if (letter != '\\') { text += letter; continue; }
            if (at >= end) return false;
            letter = *at++;
            if (letter == 'u') {
                unsigned code = 0, low = 0;
                if (!hex4(code)) return false;
                if (code >= 0xD800 && code < 0xDC00 && word("\\u") && hex4(low)) code = 0x10000 + ((code - 0xD800) << 10) + ((low - 0xDC00) & 0x3FF);
                if (code < 0x80) text += static_cast<char>(code);
                else {
                    int more = code < 0x800 ? 1 : code < 0x10000 ? 2 : 3;
                    text += static_cast<char>((0xFF00 >> (more + 1) & 0xFF) | code >> 6 * more);
                    while (more--) text += static_cast<char>(0x80 | (code >> 6 * more & 0x3F));
                }
            } else {
                const char* place = std::strchr("b\bf\fn\nr\rt\t", letter);
                text += place && letter ? place[1] : letter;
            }
        }
        if (at >= end) return false;
        at++;
        lua.pushlstring(state, text.data(), text.size());
        return true;
    }
    bool value(int depth = 0)
    {
        if (depth > MAX_DEPTH || !lua.checkstack(state, 4)) return false;
        space();
        if (at >= end) return false;
        if (*at == '"') return string();
        if (take('{')) {
            lua.createtable(state, 0, 0);
            if (take('}')) return true;
            do {
                space();
                if (!string() || !take(':') || !value(depth + 1)) return false;
                lua.rawset(state, -3);
            } while (take(','));
            return take('}');
        }
        if (take('[')) {
            lua.createtable(state, 0, 0);
            if (take(']')) return true;
            int index = 0;
            do {
                if (!value(depth + 1)) return false;
                lua.rawseti(state, -2, ++index);
            } while (take(','));
            return take(']');
        }
        if (word("null")) { lua.pushnil(state); return true; }
        if (word("true")) { lua.pushboolean(state, 1); return true; }
        if (word("false")) { lua.pushboolean(state, 0); return true; }
        double number = 0;
        auto result = std::from_chars(at, end, number);
        if (result.ec != std::errc()) return false;
        at = result.ptr;
        lua.pushnumber(state, number);
        return true;
    }
};

struct Request { std::wstring host, path, token; std::string etag; unsigned mission; };
struct { int status; int wait; std::string body; bool ready; } answer;
std::wstring host, path, token;
std::string etag;
unsigned mission;
bool busy;
SRWLOCK lock = SRWLOCK_INIT;
struct Locked { Locked() { AcquireSRWLockExclusive(&lock); } ~Locked() { ReleaseSRWLockExclusive(&lock); } };
struct Handle { HINTERNET handle; ~Handle() { if (handle) WinHttpCloseHandle(handle); } operator HINTERNET() const { return handle; } };

int header_number(HINTERNET request, const wchar_t* name)
{
    DWORD value = 0, size = sizeof(value);
    return WinHttpQueryHeaders(request, WINHTTP_QUERY_CUSTOM | WINHTTP_QUERY_FLAG_NUMBER, name, &value, &size, WINHTTP_NO_HEADER_INDEX) && value < 86400 ? static_cast<int>(value) : 0;
}

int get(const Request& asked, std::string& body, std::string& new_etag, int& wait)
{
    Handle session{WinHttpOpen(L"A-29B", WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, nullptr, nullptr, 0)};
    if (!session) return 0;
    WinHttpSetTimeouts(session, 5000, 5000, 5000, 10000);
    Handle connection{WinHttpConnect(session, asked.host.c_str(), INTERNET_DEFAULT_HTTPS_PORT, 0)};
    if (!connection) return 0;
    Handle request{WinHttpOpenRequest(connection, L"GET", asked.path.c_str(), nullptr, nullptr, nullptr, WINHTTP_FLAG_SECURE)};
    if (!request) return 0;
    DWORD unpack = WINHTTP_DECOMPRESSION_FLAG_GZIP, off = WINHTTP_DISABLE_REDIRECTS | WINHTTP_DISABLE_COOKIES | WINHTTP_DISABLE_AUTHENTICATION;
    WinHttpSetOption(request, WINHTTP_OPTION_DECOMPRESSION, &unpack, sizeof(unpack));
    if (!WinHttpSetOption(request, WINHTTP_OPTION_DISABLE_FEATURE, &off, sizeof(off))) return 0;
    std::wstring headers = CLIENT + (L"X-Phone-Token: " + asked.token);
    if (!asked.etag.empty()) headers += L"\r\nIf-None-Match: " + std::wstring(asked.etag.begin(), asked.etag.end());
    if (!WinHttpSendRequest(request, headers.c_str(), static_cast<DWORD>(-1), nullptr, 0, 0, 0) || !WinHttpReceiveResponse(request, nullptr)) return 0;

    DWORD status = 0, size = sizeof(status);
    if (!WinHttpQueryHeaders(request, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, nullptr, &status, &size, nullptr)) return 0;
    wait = header_number(request, status == 200 || status == 304 ? L"X-Next" : L"Retry-After");
    wchar_t tag[100];
    size = sizeof(tag);
    if (WinHttpQueryHeaders(request, WINHTTP_QUERY_ETAG, nullptr, tag, &size, nullptr)) for (const wchar_t* p = tag; *p; p++) new_etag += static_cast<char>(*p);
    char part[8192];
    while (WinHttpReadData(request, part, sizeof(part), &size)) {
        if (size == 0) return static_cast<int>(status);
        body.append(part, size);
        if (body.size() > MAX_BODY) return 0;
    }
    return 0;
}

DWORD WINAPI fetch(void* parameter)
{
    Request* asked = static_cast<Request*>(parameter);
    std::string body, new_etag;
    int wait = 0, status = get(*asked, body, new_etag, wait);
    {
        Locked locked;
        if (asked->mission == mission) {
            if (status == 200) etag = new_etag;
            answer = {status, wait, std::move(body), true};
            busy = false;
        }
    }
    delete asked;
    return 0;
}

}

extern "C" {

__declspec(dllexport) int server_open(lua_State* state)
{
    static const bool have_lua = find_lua();
    if (!have_lua) return 0;
    HMODULE self;
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN | GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS, reinterpret_cast<LPCWSTR>(&server_open), &self);
    auto text = [state](int index) {
        std::size_t length = 0;
        const char* letters = lua.tolstring(state, index, &length);
        return letters ? std::wstring(letters, letters + length) : std::wstring();
    };
    Locked locked;
    mission++;
    busy = false;
    answer = {};
    etag.clear();
    host = text(1), path = text(2), token = text(3);
    lua.pushboolean(state, !host.empty() && !path.empty());
    return 1;
}

__declspec(dllexport) int server_ask(lua_State*)
{
    Locked locked;
    if (busy || host.empty()) return 0;
    Request* asked = new Request{host, path, token, etag, mission};
    HANDLE thread = CreateThread(nullptr, 0, fetch, asked, 0, nullptr);
    if (!thread) { delete asked; return 0; }
    CloseHandle(thread);
    busy = true;
    return 0;
}

__declspec(dllexport) int server_poll(lua_State* state)
{
    Locked locked;
    if (!answer.ready) return 0;
    answer.ready = false;
    int top = lua.gettop(state);
    lua.pushnumber(state, answer.status);
    lua.pushnumber(state, answer.wait);
    Json json{state, answer.body.data(), answer.body.data() + answer.body.size()};
    if (!json.value()) {
        lua.settop(state, top + 2);
        lua.pushnil(state);
        if (answer.status == 200) etag.clear();
    }
    return 3;
}

}
