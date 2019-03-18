using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class SelectNavigateHistoryMessage : MessageBase {
        public string ViewName { get; set; }
    }
}