namespace Fifteengame.Services;

public interface IAdService
{
    /// <summary>Called every time a game starts; shows an interstitial every few games.</summary>
    void OnGameStarted();
}
