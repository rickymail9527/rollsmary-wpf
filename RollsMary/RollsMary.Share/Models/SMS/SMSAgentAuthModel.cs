namespace RollsMary.Share.Models.SMS {
    public class SMSAgentAuthModel {

        public string wAgentCodeIn { get; set; }



        private string __wCName;

        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        private string __wEName;
        public string wEName {
            get {
                return Utils.GetSMSMaskClientName(__wEName);
            }
            set {
                __wEName = value;
            }
        }

        public string wAuthIdentity { get; set; }

        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }
    }
}