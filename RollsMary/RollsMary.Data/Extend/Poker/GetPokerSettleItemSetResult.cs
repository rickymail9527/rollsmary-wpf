using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerSettleItemSetResult {
        private string _RecordState = "N";
        private string _SettleCurrCode_Display;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public string SettleCurrCode_Display {
            get { return _SettleCurrCode_Display = SettleCurrCode; }
            set { _SettleCurrCode_Display = SettleCurrCode; }
        }
    }
}