using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model.Messages {
    public class ChartDisplayModelMessage : MessageBase {
        public string wGroupTypeCode { get; set; }
        public string wGroupAgentList { get; set; }
    }
}
