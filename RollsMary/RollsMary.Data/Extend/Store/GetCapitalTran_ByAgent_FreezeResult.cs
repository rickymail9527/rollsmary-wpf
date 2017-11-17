using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetCapitalTran_ByAgent_FreezeResult {
        private decimal? _wWithdrawAmt;

        [DataMember]
        public decimal? wWithdrawAmt { get { return _wWithdrawAmt; } set { _wWithdrawAmt = value; } }
    }
}