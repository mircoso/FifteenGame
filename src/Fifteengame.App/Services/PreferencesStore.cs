using Fifteengame.Core;

namespace Fifteengame.Services;

/// <summary><see cref="IKeyValueStore"/> backed by MAUI <see cref="IPreferences"/>.</summary>
public sealed class PreferencesStore(IPreferences preferences) : IKeyValueStore
{
    public string? Get(string key) => preferences.Get<string?>(key, null);

    public void Set(string key, string value) => preferences.Set(key, value);
}
