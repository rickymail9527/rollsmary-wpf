using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {

    public partial class GetIOUPenaltyDailyDtlResult {
        private int _wRecordState = -1;

        [DataMember]
        public int wRecordState {
            get {
                return _wRecordState;
            }
            set { _wRecordState = value; }
        }
    }
}