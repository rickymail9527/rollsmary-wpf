namespace RollsMary.Share.Models.SMS {

    public class SMSGlobalModel {
        public string wLineGrpCompCName { get; set; }

        public string wLineGrpCompEName { get; set; }

        public string wEnquiryTel { get; set; }

        public string wGlobalUpdBy { get; set; }

        private string __wGlobalAuthBy;
        public string wGlobalAuthBy {
            get {
                if (string.IsNullOrWhiteSpace(__wGlobalAuthBy)) {
                    return string.Empty;
                } else {
                    return "<wtxtAuthCName>: " + __wGlobalAuthBy;
                }
            }
            set {
                __wGlobalAuthBy = value;
            }
        }

    }
}