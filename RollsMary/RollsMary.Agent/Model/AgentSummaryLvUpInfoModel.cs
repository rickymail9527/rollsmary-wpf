namespace RollsMary.Agent.Model {

    public class AgentSummaryLvUpInfoModel {

        public string wType { get; set; }
        public decimal? wAmount { get; set;}
        public decimal? wIOUNotExpired { get; set; }
        public decimal? wIOUExpired { get; set; }
        public decimal? wCredit { get; set; }
        public decimal? wBalance { get; set; }

        public decimal? wAmount_p { get; set; }
        public decimal? wIOUNotExpired_p { get; set; }
        public decimal? wIOUExpired_p { get; set; }
        public decimal? wCredit_p { get; set; }
        public decimal? wBalance_p { get; set; }

    }
}