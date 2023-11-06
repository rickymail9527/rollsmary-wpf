using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {
    public class FlowMTBPointToAdmissionModel : ModelBase {
        public long RowID { get; set; }
        public string CustCName { get; set; }
        public decimal Amount { get; set; }
        public decimal TelbBPlayRatio { get; set; }
        public string CurrCode { get; set; }

        public decimal RealAmount { get; set; }
    }
}
