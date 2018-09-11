namespace RollsMary.Share.Models.Chart {
    /// <summary>
    /// 用于Chart顯示 
    /// </summary>
    public class ChartPieDisplayModel {
        /// <summary>
        /// ●圓點邊的字，只有一行時設置這個Name, 
        /// e.g. 業績->地區分佈 ●澳門
        /// (有兩行時，設置另外First &  Second Name)
        /// </summary>
        public string wPointName { get; set; }
        /// <summary>
        /// ●圓點邊的字，多于一行時設置這個Name，第一行
        /// e.g. ● 未入場
        ///        未接觸
        /// 
        /// </summary>
        public string wPointFirstName { get; set; }
        /// <summary>
        ///  ●圓點邊的字，多于一行時設置這個Name，第二行
        /// </summary>
        public string wPointSecondName { get; set; }
        /// <summary>
        /// 描述1
        /// e.g. 業績->地區分佈->  27%，80戶
        /// </summary>
        public string wSubDesc { get; set; }
        /// <summary>
        /// 描述2
        /// e.g. 業績->地區分佈->  21，6000(萬）
        /// </summary>
        public string wLastDesc { get; set; }

        /// <summary>
        /// =wGroupType + wGroupCode,用于Click傳參數
        /// </summary>
        public string wGroupTypeCode { get; set; }

        public string wGroupAgentList { get; set; }
    }
}
