using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentAccountTiersModel {
        public string wAgentCode { get; set; }
        public string wAgentCName {
            get {
                return wCName;
            }

        }

        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }
        public string wAgentNo { get; set; }
        public string wShareGrp { get; set; }
        public string wAccountCardType { get; set; }
        public List<SMSAgentFollowModel> wSMSAgentFollowList { get; set; }
        public string wSMSAgentFollowStr {
            get {
                string _rtnStr = "";

                if (wSMSAgentFollowList.Count > 0) {
                    //_rtnStr += Environment.NewLine + "跟進組別/人員 : ";

                    foreach (var _af in wSMSAgentFollowList) {
                        _rtnStr += Environment.NewLine + string.Format("{0} {1}",
                            _af.wCName,
                            _af.wTel + "; "
                            );
                    }
                }

                return _rtnStr;
            }

            set { wSMSAgentFollowStr = value; }
        }
    }
}