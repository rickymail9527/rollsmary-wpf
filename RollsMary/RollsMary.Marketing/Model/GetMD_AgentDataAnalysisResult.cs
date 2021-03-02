namespace RollsMary.Marketing.Model {
    /// <summary>
    /// 用于Demo->,正式Get數據后要刪除此文件（對應數據庫取得市場部圖的Data）
    /// </summary>
    public class GetMD_AgentDataAnalysisResult {

        /// <summary>
        /// Tab類型 e.g.業績(Achieve),入場
        /// </summary>
        public string wTabType { get; set; }
        /// <summary>
        /// 對應某個圖
        /// e.g. 地區分佈圖(Area)
        /// </summary>
        public string wGroupType { get; set; }
        /// <summary>
        /// 名稱,如果Pie的名稱要分兩行顯示,則要加特殊符號"," .e.g. ● 未入場
        ///                                    未接觸
        /// </summary>
        public string wGroupName { get; set; }
        /// <summary>
        /// 百分比 
        /// </summary>
        public decimal wGroupPercent { get; set; }
        /// <summary>
        /// 戶
        /// </summary>
        public int wGroupAgentCnt { get; set; }
        /// <summary>
        /// Bar圖的次數
        /// e.g.業績 --> 海外團出團次數
        /// </summary>
        public int wGroupOtherCnt { get; set; }
        /// <summary>
        /// LastDesc 顯示的金額.e.g.業績 --> 地區分佈/產品分佈 金額
        /// </summary>
        public decimal wGroupAmtHKD { get; set; }
        /// <summary>
        /// 估計是輸贏排名時的正數/負數
        /// </summary>
        public decimal wGroupOtherAmtHKD { get; set; }

        public int wOrder { get; set; }
    }
}
