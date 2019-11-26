using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {
    public class SMSAgentFollowUpdModel {
        private string _wAgentType;
        public string _wContent;

        public SMSAgentFollowUpdModel() {
            wADAccounts = new Dictionary<long, string>();
        }

        public string wType { get; set; }
        public string wTypeStr {
            get {
                return string.Format("<{0}>", wType);
            }
        }
        public DateTime wDateTime { get; set; }
        public int wCompNo { get; set; }
        public string wContent {
            get {
                if (wType == Lang.txtSMSAGENTFOLLOWUPD_NEW) {
                    return string.Format(Lang.wDateTime + ": {0} {1}", SysInfo.UcCompany.Where(m => m.wCompNo == wCompNo).Select(s => s.wCName).FirstOrDefault(), wDateTime.ToString("yyyy-MM-dd HH:mm"));
                }

                return _wContent;
            }
            set {
                _wContent = value;
            }
        }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentCName { get; set; }
        public string wNickName { get; set; }
        public string wAgentType {
            get {
                return "<wtxtAgentType_" + (string.IsNullOrEmpty(_wAgentType) ? "GAMBLERS" : _wAgentType) + ">";
            }
            set {
                _wAgentType = value;
            }
        }
        public string wAgentFollow { get; set; }
        public Dictionary<long, string> wADAccounts { get; set; }
    }
}
