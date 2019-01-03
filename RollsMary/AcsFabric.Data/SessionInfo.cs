using System;

namespace AcsFabric.Data {

    public interface ISessionInfo {

        string UserId { get; set; }

        string SessionToken { get; set; }

        string SessionTime { get; set; }

        string SessionCulture { get; set; }

        string ServerId { get; set; }
    }

    public class SessionInfo : ISessionInfo {

        public string UserId { get; set; }

        public string SessionToken { get; set; }

        public string SessionTime { get; set; }

        public string SessionCulture { get; set; }

        public string ServerId { get; set; }

        public override string ToString() {
            return String.Format("SessionToken={0}&ServerId={1}&UserId={2}&SessionTime={3}&SessionCulture={4}", SessionToken, ServerId, UserId, SessionTime, SessionCulture);
        }
    }
}