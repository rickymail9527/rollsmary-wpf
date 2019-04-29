namespace RollsMary.Marketing.Model {
    public class GetMD_AgentDataAnalysisV2Result {
        public string wTabType { get; set; }
        public string wGroupType { get; set; }
        public string wGroupCode { get; set; }
        public string wGroupName { get; set; }
        public int? wSeqNo { get; set; }
        public int? wGroupAgentCnt { get; set; }
        public int? wGroupOtherCnt { get; set; }
        public decimal? wGroupAmtHKD { get; set; }
        public decimal? wGroupOtherAmtHKD { get; set; }
        public string wGroupAgentList { get; set; }
        public string wGroupOtherAgentList { get; set; }
        public int wOrder { get; set; }
        public decimal wGroupPercent { get; set; }
    }
}
