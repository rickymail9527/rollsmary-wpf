using System.ComponentModel;

namespace RollsMary.Agent.Model {
    public class UcTelInputModel : INotifyPropertyChanged {
        public long RowID { get; set; }
        public string wDialCode { get; set; }
        public string wTel { get; set; }
        public int wSeq { get; set; }

        private string _wSMSGrpDisplay;
        public string wSMSGrpDisplay {
            get { return _wSMSGrpDisplay; }
            set {
                _wSMSGrpDisplay = value;
                if (_wSMSGrpDisplay == "TEL_GRP_OTHERS") {
                    TEL_GRP_TEL = 'A';
                    TEL_GRP_APP = 'T';
                    TEL_GRP_OTHERS = 'A';
                } else {
                    TEL_GRP_OTHERS = 'T';
                    TEL_GRP_APP = 'T';
                    TEL_GRP_TEL = 'A';
                }
            }
        }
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
        private char _TEL_GRP_APP = 'T';
        private char _TEL_GRP_OTHERS = 'T';

        public char TEL_GRP_TEL { get { return _TEL_GRP_TEL; } set { _TEL_GRP_TEL = value; OnPropertyChanged("TEL_GRP_TEL"); } }
        public char TEL_GRP_APP { get { return _TEL_GRP_APP; } set { _TEL_GRP_APP = value; OnPropertyChanged("TEL_GRP_APP"); } }
        public char TEL_GRP_OTHERS { get { return _TEL_GRP_OTHERS; } set { _TEL_GRP_OTHERS = value; OnPropertyChanged("TEL_GRP_OTHERS"); } }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
