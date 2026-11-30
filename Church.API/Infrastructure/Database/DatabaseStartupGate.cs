namespace Church.API.Infrastructure.Database
{
    /// <summary>
    /// Tracks whether EF migrate + schema repair have succeeded for this process.
    /// Requests that need SQL should return 503 while this is not ready instead of
    /// racing a half-initialized schema — especially when Azure→SQL connectivity flaps.
    /// </summary>
    public sealed class DatabaseStartupGate
    {
        private volatile bool _isReady;
        private volatile string _status = "initializing";

        public bool IsReady => _isReady;

        public string Status => _status;

        public void MarkReady()
        {
            _status = "ready";
            _isReady = true;
        }

        public void MarkRetrying(string reason)
        {
            _isReady = false;
            _status = "retrying: " + reason;
        }

        public void MarkFailed(string reason)
        {
            _isReady = false;
            _status = "failed: " + reason;
        }
    }
}
