namespace RollsMary.Agent.Model {
    public class MTBTelInputModel {
        public long RowID { get; set; }

        public string wCountryCode { get; set; }
        public string wDialCode { get; set; }
        public string wTel { get; set; }
        public int wSeq { get; set; }

        private string _wSMSGrpDisplay;
        public string wSMSGrpDisplay {
            get { return _wSMSGrpDisplay; }
            set {
                _wSMSGrpDisplay = value;/*
                if (_wSMSGrpDisplay == "TEL_GRP_OTHERS") {
                    TEL_GRP_TEL = 'A';
                    TEL_GRP_APP = 'T';
                    TEL_GRP_OTHERS = 'A';
                } else {
                    TEL_GRP_OTHERS = 'T';
                    TEL_GRP_APP = 'T';
                    TEL_GRP_TEL = 'A';
                }
                */
            }
        }
        public string wCountryCodeAndDialCode {
            get {
                return string.Format("{0},{1}", wCountryCode, wDialCode);
            }
            set {
                if (value != null) {
                    string[] _strLst = value.Split(',');
                    if (_strLst.Length == 2) {
                        wCountryCode = _strLst[0];
                        wDialCode = _strLst[1];
                    }
                }
            }
        }
    }
}
