using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class SelectAgentNavigateHistoryMessage : MessageBase {
        public string ViewName { get; set; }
    }
}