using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class AgentNavigateHistoryRefreshMessage : MessageBase {
        public string pAgentCode { get; set; }
    }
}