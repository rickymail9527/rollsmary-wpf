using System;

namespace RollsMary.Share.Models {
    public class WsOperateTranCustHisModel {
        public object pExtensionData { get; set; }

        public long RowID { get; set; }

        public long wOperateTranRID { get; set; }

        public DateTime wOperateTranDate { get; set; }

        public decimal wCapitalHKD { get; set; }

        public decimal? wRollingHKD { get; set; }

        public decimal? wWinLossHKD { get; set; }

        public long wUpdBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wAddCapital { get; set; }
    }
}
