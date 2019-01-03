using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetIOUTranForRollingRefResult {
        private decimal _wOutstandingAmt;

        [DataMember]
        public decimal wOutstandingAmt {
            get {
                return _wOutstandingAmt;
            }
            set { _wOutstandingAmt = (wAmount ?? 0) - (wTotSetAmt ?? 0); }
        }
    }
}