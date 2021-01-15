using System;

namespace RollsMary.Share.Models.SUNERP {
    public class GetTelebetGameHistByAdmissionIDModel {
        public DateTime TranDateTime { get; set; }

        public string ZoneCd { get; set; }

        public string TranTypeCd { get; set; }

        public decimal WinLoss { get; set; }

        public decimal TranAmt { get; set; }

        public decimal BalAmt { get; set; }
    }
}
