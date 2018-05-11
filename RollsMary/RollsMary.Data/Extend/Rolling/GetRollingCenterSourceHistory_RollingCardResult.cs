using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetRollingCenterSourceHistory_RollingCardResult {


        private decimal _wICRAmount = 0;
        [DataMember]
        public decimal wICRAmount {
            get {

                return _wICRAmount;
            }
            set { _wICRAmount = value; }
        }
    }
}