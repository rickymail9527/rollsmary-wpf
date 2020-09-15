namespace RollsMary.Share.Models.SMS {
    public class SMSAgentSpecialCreateRemindModel {
        public string wRemindAgentType { get; set; }

        public string wRemindType { get; set; }

        public string wUpLvlAgentCodeIn { get; set; }



        private string __wUpLvlAgentCName;
        public string wUpLvlAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlAgentCName);
            }
            set {
                __wUpLvlAgentCName = value;
            }
        }

        public string wUpLvlAgentCode { get; set; }

        public string wUpLvlAgentCode_Display { get; set; }

        public string wUpLvlAgentCode_Old { get; set; }

        public char wUpLvlSex { get; set; }

        public char wUpLvlIsExistMDFollow { get; set; }

        public char wUpLvlIsExistVIPFollow { get; set; }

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

        public string wAgentCode_Display { get; set; }

        public string wAgentCode_Old { get; set; }

        public char wSex { get; set; }

        public char wIsExistMDFollow { get; set; }

        public char wIsExistVIPFollow { get; set; }
    }
}
