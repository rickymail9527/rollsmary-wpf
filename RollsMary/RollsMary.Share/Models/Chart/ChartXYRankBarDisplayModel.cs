namespace RollsMary.Share.Models.Chart {
    /// <summary>
    /// 用于Chart Bar Rolling 轉碼排名 &  WinLoss輸贏排名
    /// </summary>
    public class ChartXYRankBarDisplayModel {
        public long wRank { get; set; }
        public string wRankDisplay { get; set; }
        public string wToolTipLine1 { get; set; }
        public string wToolTipLine2 { get; set; }
        public string wGroupTypeCode { get; set; }
        public bool wShowShare { get; set; }
        public bool wShowMarketLevelType { get; set; }
    }
}
