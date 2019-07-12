using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {
    public partial class SetGroupMarkerTradeResult {
        private string _wTransferName;

        [DataMember]
        public string wTransferName {
            get {
                return AcsUtils.GetTranferName(wTransferType, wType);
            }
            set { _wTransferName = value; }
        }
    }
}
