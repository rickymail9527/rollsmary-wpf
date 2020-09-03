namespace RollsMary.Share.Models.SMS {
    public class SMSIOUWarnOneDayToOverdueModel {
        public string wAgentCodeIn { get; set; }

        public string wRefNo { get; set; }

        public string wAmountStr { get; set; }

        public string wOutstandingStr { get; set; }

        public string wCurrCode { get; set; }

        public string wDueDateStr { get; set; }

        public string wAgentCode_Display { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentNickName;
        public string wAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentNickName);
            }
            set {
                __wAgentNickName = value;
            }
        }

        private string __wMDBOSS_CName;
        public string wMDBOSS_CName {
            get {
                return Utils.GetSMSMaskClientName(__wMDBOSS_CName);
            }
            set {
                __wMDBOSS_CName = value;
            }
        }

        private string __wMDBOSS_NickName;
        public string wMDBOSS_NickName {
            get {
                return Utils.GetSMSMaskClientName(__wMDBOSS_NickName);
            }
            set {
                __wMDBOSS_NickName = value;
            }
        }

        public string wLvlAgentCodeIn { get; set; }

        public string wLvlAgentCode_Display { get; set; }



        private string __wLvlAgentCName;
        public string wLvlAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wLvlAgentCName);
            }
            set {
                __wLvlAgentCName = value;
            }
        }


        private string __wLvlAgentNickName;
        public string wLvlAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wLvlAgentNickName);
            }
            set {
                __wLvlAgentNickName = value;
            }
        }


        private string __wLvlMDBOSS_CName;
        public string wLvlMDBOSS_CName {
            get {
                return Utils.GetSMSMaskClientName(__wLvlMDBOSS_CName);
            }
            set {
                __wLvlMDBOSS_CName = value;
            }
        }
        private string __wLvlMDBOSS_NickName;
        public string wLvlMDBOSS_NickName {
            get {
                return Utils.GetSMSMaskClientName(__wLvlMDBOSS_NickName);
            }
            set {
                __wLvlMDBOSS_NickName = value;
            }
        }

        public string wAgentFollowStr { get; set; }
    }
}
