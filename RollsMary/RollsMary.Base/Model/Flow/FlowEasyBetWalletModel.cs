using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {
    public class FlowEasyBetWalletModel : ModelBase {

        public string wStatus { get; set; }

        public long wTelebetWalletRowID { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }
    }
}
