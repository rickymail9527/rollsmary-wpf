namespace RollsMary.Queue.Model {
    public class MDAgentFollowUpdModel {
        public long RowID { get; set; }

        public long wAgentFollowMovementRid { get; set; }

        public System.Nullable<long> wAgentFollowDtlRid { get; set; }

        public string wAgentCodeIn { get; set; }

        public System.Nullable<long> wTeamRid { get; set; }

        public System.Nullable<long> wUsrRid { get; set; }

        public System.Nullable<char> wIsMainInCharge { get; set; }

        public System.Nullable<long> wTeamRid_org { get; set; }

        public System.Nullable<long> wUsrRid_org { get; set; }

        public System.Nullable<char> wIsMainInCharge_org { get; set; }

        public char wAction { get; set; }

        public System.DateTime wUpdDt { get; set; }

        public long wUpdBy { get; set; }

        public string wTeamName { get; set; }

        public string wUsrName { get; set; }

        public string wADAccount { get; set; }

        public string wTeamName_org { get; set; }

        public string wUsrName_org { get; set; }

        public string wADAccount_org { get; set; }
    }
}
