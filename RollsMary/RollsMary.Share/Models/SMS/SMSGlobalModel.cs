using System.Text.RegularExpressions;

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

        //OP#530 處理SE與EH合併 判斷wCompanyName呈現 星凱 or 星匯
        private string __wLocationGrp;
        public string wLocationGrp {
            get {
                return string.IsNullOrEmpty(__wLocationGrp)? string.Empty : $"<wtxt{__wLocationGrp}>";
            }
            set {
                __wLocationGrp = value;
            }
        }


    }
}
