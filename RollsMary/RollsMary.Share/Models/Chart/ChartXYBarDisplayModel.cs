namespace RollsMary.Share.Models.Chart {
    /// <summary>
    /// 用于Chart Bar的顯示
    /// </summary>
    public class ChartXYBarDisplayModel {
        /// <summary>
        /// Bar上面的文字描述
        /// e.g.  5團，2戶
        /// </summary>
        public string wBarDesc { get; set; }
        /// <summary>
        /// 軸上面的描述
        /// e.g.1月
        /// </summary>
        public string wArgumentDesc { get; set; }
        /// <summary>
        /// =wGroupType + wGroupCode,用于Click傳參數
        /// </summary>
        public string wGroupTypeCode { get; set; }
        /// <summary>
        /// 與wGroupTypeCode 同樣用途, 只有在使用UcChartXYStackedVerticalView, 為了區分顏色才使用
        /// </summary>
        public string wGroupTypeCode2 { get; set; }
        /// <summary>
        /// Agent List string
        /// </summary>
        public string wGroupAgentList { get; set; }
    }
}
