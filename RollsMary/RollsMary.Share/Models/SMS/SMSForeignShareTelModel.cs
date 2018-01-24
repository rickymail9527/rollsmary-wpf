using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSForeignShareTelModel {
        public System.Nullable<long> rowID { get; set; }

        public System.Nullable<long> wForeignTranRID { get; set; }

        public string wAgentCName { get; set; }

        public string wType { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wShareCName { get; set; }

        public string wTelSMS { get; set; }

        public string wIsSMSShowAllRatio { get; set; }

        public string wIsSMSShowAgent { get; set; }

        public string wIsManagement { get; set; }

        public string wAgentPortionStr { get; set; }

        public string wForeignAgent { get; set; }

        public string wForeignAgentNickName { get; set; }

        public string wCustomerCName { get; set; }

        public string wForeignAgentEng { get; set; }

        public string wCustomerEName { get; set; }

        public List<SMSAgentAuthModel> wSMSAgentAuthLst { get; set; }

        public string wSMSAgentAuthStr {
            get {
                string _rtnStr = "";
                int _count = 0;

                if (wSMSAgentAuthLst != null) {
                    if (wSMSAgentAuthLst.Count > 0) {
                        _rtnStr += Environment.NewLine + "幕後老闆 : ";

                        foreach (var _auth in wSMSAgentAuthLst) {
                            if (_count > 0)
                                _rtnStr += ", ";
                            _rtnStr += _auth.wCName + (string.IsNullOrEmpty(_auth.wNickName) ? "" : " - " + _auth.wNickName);
                            _count++;
                        }
                    }
                }

                return _rtnStr;
            }

            set { wSMSAgentAuthStr = value; }
        }
    }
}