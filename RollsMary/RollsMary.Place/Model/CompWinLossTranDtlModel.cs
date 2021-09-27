using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Place.Model {
    public class CompWinLossTranDtlModel : ModelBase {

        public long RowID { get; set; }

        public long wCompWLTranRowID { get; set; }
    
        public string wCompName { get; set; }

        public System.DateTime wCurDateTime { get; set; }

        public string wChipType { get; set; }

        public decimal wWinLossAmt { get; set; }

        public decimal wBuyChipAmt { get; set; }

        public decimal wRollingAmt { get; set; }

        public decimal wCasinoWinLossAmt { get; set; }

        public string wCurrCode { get; set; }

        //public decimal? wFxRate { get; set; }

        //public decimal wSettleWinLossAmt { get; set; }

        //public decimal wSettleBuyChipAmt { get; set; }

        //public decimal wSettleRollingAmt { get; set; }

        //public decimal wSettleCasinoWinLossAmt { get; set; }

        //public string wSettleCurrCode { get; set; }

        public long wUpdBy { get; set; }

        public System.DateTime wUpdDt { get; set; }

        public string wHeaderCurrCode { get; set; }
    }
}
