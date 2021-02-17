using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    public partial class GetInterestRate_ByRowIDResult {
        private string _wLocationGrp;

        [DataMember]
        public string wLocationGrp {
            get {
                return _wLocationGrp;
            }
            set { _wLocationGrp = value; }
        }
    }
}