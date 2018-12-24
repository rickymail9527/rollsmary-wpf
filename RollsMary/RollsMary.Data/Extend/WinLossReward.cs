using System;

namespace RollsMary.Data.Extension {

    public class WinLossReward {
        public string wUserId { get; set; }

        public decimal wTotalBet { get; set; }

        public decimal wTotalWinLose { get; set; }

        public WinLossReward() {
            this.wUserId = String.Empty;
            this.wTotalBet = 0;
            this.wTotalWinLose = 0;
        }
    }
}