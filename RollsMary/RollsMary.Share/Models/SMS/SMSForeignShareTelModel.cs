using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSForeignShareTelModel {
        public System.Nullable<long> rowID { get; set; }

        public System.Nullable<long> wForeignTranRID { get; set; }


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wType { get; set; }

        public string wAgentCodeIn { get; set; }

        private string __wShareCName;
        public string wShareCName {
            get {
                return Utils.GetSMSMaskClientName(__wShareCName);
            }
            set {
                __wShareCName = value;
            }
        }

        public string wTelSMS { get; set; }

        public string wIsSMSShowAllRatio { get; set; }

        public string wIsSMSShowAgent { get; set; }

        public string wIsManagement { get; set; }

        public string wAgentPortionStr { get; set; }

        public string wForeignAgent { get; set; }

        private string __wForeignAgentNickName;
        public string wForeignAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wForeignAgentNickName);
            }
            set {
                __wForeignAgentNickName = value;
            }
        }


        private string __wCustomerCName;

        public string wCustomerCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustomerCName, true);
            }
            set {
                __wCustomerCName = value;
            }
        }


        public string wForeignAgentEng { get; set; }

        private string __wCustomerEName;

        public string wCustomerEName {
            get {
                return Utils.GetSMSMaskClientName(__wCustomerEName, true);
            }
            set {
                __wCustomerEName = value;
            }
        }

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