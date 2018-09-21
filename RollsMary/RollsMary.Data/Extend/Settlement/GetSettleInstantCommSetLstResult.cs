using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {
    public partial class GetSettleInstantCommSetLstResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
