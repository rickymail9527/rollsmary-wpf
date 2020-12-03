namespace RollsMary.Share.Models.SMS {
    public class SMSAgentSpecialCreateModel {
        public string wSpecialCreateDeptCName { get; set; }

        public string wSpecialCreateContentTitle { get; set; }

        public string wUpLvlAgentCodeIn { get; set; }

        public string wUpLvlAgentCode { get; set; }

        public string wUpLvlAgentCode_Display { get; set; }


        private string __wUpLvlAgentCName;

        public string wUpLvlAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlAgentCName);
            }
            set {
                __wUpLvlAgentCName = value;
            }
        }


        private string __wUpLvlNickName;
        public string wUpLvlNickName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlNickName);
            }
            set {
                __wUpLvlNickName = value;
            }
        }

        public string wUpLvlMDBOSS_AgentCodeIn { get; set; }


        private string __wUpLvlMDBOSS_CName;

        public string wUpLvlMDBOSS_CName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlMDBOSS_CName);
            }
            set {
                __wUpLvlMDBOSS_CName = value;
            }
        }

        private string __wUpLvlMDBOSS_NickName;
        public string wUpLvlMDBOSS_NickName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlMDBOSS_NickName);
            }
            set {
                __wUpLvlMDBOSS_NickName = value;
            }
        }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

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


        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }

        public string wCrtByCName { get; set; }

        public string wCrtByUsrId { get; set; }
    }
}
