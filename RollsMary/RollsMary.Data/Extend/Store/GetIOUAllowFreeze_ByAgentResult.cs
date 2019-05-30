using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetIOUAllowFreeze_ByAgentResult {
        private decimal? _wFreezeAmt;

        [DataMember]
        public decimal? wFreezeAmt { get { return _wFreezeAmt; } set { _wFreezeAmt = value; } }

        private string _wRemark;

        [DataMember]
        public string wRemark {
            get {
                return _wRemark;
            }
            set { _wRemark = value; }
        }
    }
}