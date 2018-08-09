using System;

namespace RollsMary.Share.Models {

    public class RollingCentreCheckOutModel {

        public string wBatchGuid { get; set; }
        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCounter { get; set; }

        public string wRollTranNo { get; set; }

        public string wAgentCodeIn { get; set; }

        public long wUpdBy { get; set; }

        public long wAuthBy { get; set; }

        public DateTime? wOutDateTime { get; set; }

        public string wCurrCode { get; set; }

        public decimal wTableCheckOutAmt { get; set; }

        public decimal wTips { get; set; }

        public decimal wWinLoss { get; set; }

        public decimal wChip { get; set; }

        public decimal wCashChip { get; set; }


    }
}
