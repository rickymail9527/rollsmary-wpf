using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSForeignTranDtlModel {

        public int wSeqNo { get; set; }

        public decimal wCapitalThisGame { get; set; }

        public decimal wCapital { get; set; }

        public decimal wRolling { get; set; }

        public decimal wWinLoss { get; set; }

        public DateTime wDate { get; set; }
    }
}