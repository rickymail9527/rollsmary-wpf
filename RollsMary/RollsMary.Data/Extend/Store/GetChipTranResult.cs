using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetChipTranResult {
        private decimal? _wWithdrawAmt;

        [DataMember]
        public decimal? wWithdrawAmt { get { return _wWithdrawAmt; } set { _wWithdrawAmt = value; } }

        private decimal? _wWithdrawAmt_Store;

        [DataMember]
        public decimal? wWithdrawAmt_Store { get { return _wWithdrawAmt_Store; } set { _wWithdrawAmt_Store = value; } }

        private decimal? _wWithdrawAmt_Win;

        [DataMember]
        public decimal? wWithdrawAmt_Win { get { return _wWithdrawAmt_Win; } set { _wWithdrawAmt_Win = value; } }

        private string _wIsOffline = "N";

        [DataMember]
        public string wIsOffline { get { return _wIsOffline; } set { _wIsOffline = value; } }
    }
}