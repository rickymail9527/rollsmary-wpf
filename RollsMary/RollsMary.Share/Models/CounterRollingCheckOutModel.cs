namespace RollsMary.Share.Models {

    public class CounterRollingCheckOutModel {
        public int wCompNo { get; set; }

        public string wRollTranNo { get; set; }

        public long wUpdBy { get; set; }

        public string wAgentCodeIn { get; set; }

        public System.DateTime wOutDateTime { get; set; }


        /// <summary>
        /// 離枱數
        /// </summary>
        public decimal wTableCheckOutAmt { get; set; }

        /// <summary>
        /// 水錢
        /// </summary>
        public decimal wTips { get; set; }

        /// <summary>
        /// 上下數
        /// </summary>
        public decimal wWinLoss { get; set; }


    }
}