using System;

namespace RollsMary.Share.Models {
    public class RollingCentreExchangeV2Model {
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

        public decimal wPreTableCheckOutAmt { get; set; }
        public decimal wTableCheckOutAmt { get; set; }

        public decimal wTips { get; set; }
        public decimal wCashOut { get; set; }

        public decimal wWinLoss { get; set; }

        public decimal wChip { get; set; }

        public decimal wCashChip { get; set; }
        public decimal wPokerChip { get; set; }

        public string wDepositor { get; set; }

        public long wCustomerRid { get; set; }

        public string wIDNo { get; set; }

        /// <summary>
        /// --RTN_ALL = 還原全部  
        /// --RTN_LOCATION = 還原地區  
        /// --獨立SP-----RTN_CURR = 還原貨幣(還原貨幣要睇條件, 只可以發生係離場時揀選還原地區)
        /// --RTN_R_ALL = 還原全部(取消過的交易) 
        /// --RTN_R_LOCATION = 還原地區(取消過的交易) 
        /// </summary>
        public string wRtnType { get; set; }

        public char wSuspend { get; set; }
    }
}
