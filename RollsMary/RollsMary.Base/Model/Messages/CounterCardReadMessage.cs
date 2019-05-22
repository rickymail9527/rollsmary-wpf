using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class CounterCardReadMessage : MessageBase {
        public string wAgentCode { get; set; }
        public string wAgentCName { get; set; }
    }
}