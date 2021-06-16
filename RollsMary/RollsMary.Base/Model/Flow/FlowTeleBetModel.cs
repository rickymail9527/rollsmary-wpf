using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowTeleBetModel : ModelBase {

        public string wCustomerID { get; set; }

        public long wTelebetTranDtlRid { get; set; }

        public string wTranType { get; set; }

        public string wCurrCode { get; set; }

        public string wChipCode { get; set; }

        public decimal wAmount { get; set; }

        public string wRollTypeCode { get; set; }

        public decimal wTelbBPlayRatio { get; set; }

        public decimal wRatio { get; set; }
    }
}