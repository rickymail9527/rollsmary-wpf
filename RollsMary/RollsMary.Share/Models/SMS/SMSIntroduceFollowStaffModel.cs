namespace RollsMary.Share.Models.SMS {
    public class SMSIntroduceFollowStaffModel {

        public string wAgentCodeIn { get; set; }

        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCode_Old { get; set; }

        public char? wSex { get; set; }

        public string wMDFollowStaffCName { get; set; }

        public string wMDFollowStaffTel { get; set; }

        public string wVIPFollowStaffCName { get; set; }

        public string wVIPFollowStaffTel { get; set; }

        public string wCardTypeName { get; set; }   //OP#25439,尊悦/尊盈/尊皇卡 Infinity/Premier/Royal
    }
}
