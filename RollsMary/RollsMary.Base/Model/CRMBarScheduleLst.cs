namespace RollsMary.Base.Model {
    public class CRMBarScheduleLst {

        public string wStartDate { get; set; }
        public string wStartTime { get; set; }
        public string wEndDate { get; set; }
        public string wEndTime { get; set; }
        public bool wNoEndTime { get; set; }
        public bool wIsPast { get; set; }
        public string wType { get; set; }
        public string wTypeImage { get; set; }
        public bool wVisInOut { get; set; }

        public string wTitle { get; set; }
        public string wDesc { get; set; }
        public string wStatus { get; set; }
        public string wStatusColor { get; set; }
        public string wMentionTime { get; set; }

    }
}
