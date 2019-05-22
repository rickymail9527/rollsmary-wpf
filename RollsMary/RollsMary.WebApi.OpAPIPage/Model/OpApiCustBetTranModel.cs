using System;

namespace RollsMary.WebApi.OpAPIPage.Model {
    public class OpApiCustBetTranModel {
        public int Index { get; set; }
        /// <summary>
        /// YTA000112
        /// </summary>
        public string RefNo { get; set; }
        /// <summary>
        /// 本金
        /// </summary>
        public decimal? Capital { get; set; }
        /// <summary>
        /// 日期
        /// </summary>
        public DateTime Date { get; set; }
        /// <summary>
        /// 上下數
        /// </summary>
        public decimal? WinLoss { get; set; }
        /// <summary>
        /// 轉碼
        /// </summary>
        public decimal? Rolling { get; set; }

        /// <summary>
        /// 成數
        /// </summary>
        public decimal? Multiply { get; set; }

        /// <summary>
        /// 佔成
        /// </summary>
        public string OccupiedRatio { get; set; }



    }
}
