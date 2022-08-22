using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {
    public partial class GetOutLineSettleItemSetResult {
        private string _RecordState = "N";
        private string _wSettleCurrCode_Display;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public string wSettleCurrCode_Display {
            get { return _wSettleCurrCode_Display = wSettleCurrCode; }
            set { _wSettleCurrCode_Display = wSettleCurrCode; }
        }
    }
}
