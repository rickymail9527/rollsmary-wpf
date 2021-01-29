using RollsMary.Share.Models;

namespace RollsMary.Base.Model {

    public class SMSTelModel : ModelBase {
        public long RowID { get; set; }
        public string wDialCode { get; set; }
        public string wTel { get; set; }
        public int wSeq { get; set; }
        public string wCountryCode { get; set; }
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

        public char wIsEnableAgentUpd {
            get {
                return (_SMS_GRP_AGENTUPD == 'T' || (_SMS_GRP_AGENTUPD == 'A' && RowID == 0)) ? 'A' : 'T';
            }
        }

        private char _SMS_GRP_ACCOUNT = 'T';
        private char _SMS_GRP_AGENTUPD = 'T';
        private char _SMS_GRP_COMMISSION = 'T';
        private char _SMS_GRP_BOOKING = 'T';
        private char _SMS_GRP_EXPENSE = 'T';
        private char _SMS_GRP_IOU = 'T';
        private char _SMS_GRP_OTHER = 'T';
        private char _SMS_GRP_ROLLING = 'T';
        private char _SMS_GRP_STORE = 'T';
        private char _SMS_GRP_MTHINT = 'T';
        private char _SMS_GRP_TELEBET = 'T';
        private char _SMS_GRP_PROMO = 'T';

        public char SMS_GRP_ACCOUNT { get { return _SMS_GRP_ACCOUNT; } set { _SMS_GRP_ACCOUNT = value; } }
        public char SMS_GRP_AGENTUPD { get { return _SMS_GRP_AGENTUPD; } set { _SMS_GRP_AGENTUPD = value; } }
        public char SMS_GRP_COMMISSION { get { return _SMS_GRP_COMMISSION; } set { _SMS_GRP_COMMISSION = value; } }
        public char SMS_GRP_BOOKING { get { return _SMS_GRP_BOOKING; } set { _SMS_GRP_BOOKING = value; } }
        public char SMS_GRP_EXPENSE { get { return _SMS_GRP_EXPENSE; } set { _SMS_GRP_EXPENSE = value; } }
        public char SMS_GRP_IOU { get { return _SMS_GRP_IOU; } set { _SMS_GRP_IOU = value; } }
        public char SMS_GRP_OTHER { get { return _SMS_GRP_OTHER; } set { _SMS_GRP_OTHER = value; } }
        public char SMS_GRP_ROLLING { get { return _SMS_GRP_ROLLING; } set { _SMS_GRP_ROLLING = value; } }
        public char SMS_GRP_STORE { get { return _SMS_GRP_STORE; } set { _SMS_GRP_STORE = value; } }
        public char SMS_GRP_MTHINT { get { return _SMS_GRP_MTHINT; } set { _SMS_GRP_MTHINT = value; } }
        public char SMS_GRP_TELEBET { get { return _SMS_GRP_TELEBET; } set { _SMS_GRP_TELEBET = value; } }
        public char SMS_GRP_PROMO { get { return _SMS_GRP_PROMO; } set { _SMS_GRP_PROMO = value; } }
    }

    public class IVRTelModel : ModelBase {
        public long RowID { get; set; }
        public string wDialCode { get; set; }
        public string wTel { get; set; }
        public int wSeq { get; set; }
        public string wCountryCode { get; set; }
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

        private char _TEL_GRP_TEL = 'T';
        private char _TEL_GRP_OTHERS = 'T';
        private char _TEL_GRP_APP = 'T';

        public char TEL_GRP_TEL { get { return _TEL_GRP_TEL; } set { _TEL_GRP_TEL = value; } }
        public char TEL_GRP_OTHERS { get { return _TEL_GRP_OTHERS; } set { _TEL_GRP_OTHERS = value; } }
        public char TEL_GRP_APP { get { return _TEL_GRP_APP; } set { _TEL_GRP_APP = value; } }
    }
}
