using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowBPlayModel : ModelBase {

        public long wBPlayTranRID { get; set; }

        public string wRefNo { get; set; }

        public int wSeqNo { get; set; }

        public string wStatusBPlay { get; set; }

        public decimal wAmount { get; set; }

        public long wTelebetTranDtlRowID { get; set; }
    }
}