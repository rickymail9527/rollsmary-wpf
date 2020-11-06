namespace RollsMary.Share.Models.SMS {
    public class SMSAgentFollowModel {

        public long wUsrRid { get; set; }

        public string wUsrId { get; set; }


        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        public string wDeptCode { get; set; }

        public string wDeptCName { get; set; }

        public string wTeamName { get; set; }

        public string wADAccount { get; set; }

        public string wTel { get; set; }

        public char wIsMainInCharge { get; set; }

        public string wTeamSunPeopleID { get; set; }
    }
}