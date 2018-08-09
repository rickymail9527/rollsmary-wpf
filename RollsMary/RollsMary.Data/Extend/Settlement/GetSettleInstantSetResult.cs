using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {

    public partial class GetSettleInstantSetResult {
        private long? _wUpdBy;

        [DataMember]
        public long? wUpdBy {
            get {
                return _wUpdBy;
            }
            set { _wUpdBy = value; }
        }
    }
}