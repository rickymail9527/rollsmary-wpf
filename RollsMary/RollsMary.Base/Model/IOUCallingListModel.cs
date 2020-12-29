using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class IOUCallingListModel : INotifyPropertyChanged {
        private long _RowID;
        public long RowID {
            get { return _RowID; }
            set {
                _RowID = value;
                OnPropertyChanged("RowID");
            }
        }


        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                _wAgentCodeIn = value;
                OnPropertyChanged("wAgentCodeIn");
            }
        }



        private string _wAgentCode_Display;
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set {
                _wAgentCode_Display = value;
                OnPropertyChanged("wAgentCode_Display");
            }
        }

        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set {
                _wAgentCName = value;
                OnPropertyChanged("wAgentCName");
            }
        }

        private string _wKey;
        public string wKey {
            get { return _wKey; }
            set {
                _wKey = value;
                OnPropertyChanged("wKey");
            }
        }

        private string _wStatus;
        public string wStatus {
            get { return _wStatus; }
            set {
                _wStatus = value;
                OnPropertyChanged("wStatus");
            }
        }

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set {
                _wAmount = value;
                OnPropertyChanged("wAmount");
            }
        }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                _wCurrCode = value;
                OnPropertyChanged("wCurrCode");
            }
        }

        private string _wGuid;
        public string wGuid {
            get { return _wGuid; }
            set {
                _wGuid = value;
                OnPropertyChanged("wGuid");
            }
        }


        private string _wType;
        public string wType {
            get { return _wType; }
            set {
                _wType = value;
                OnPropertyChanged("wType");
            }
        }
        private string _wDeptCode;
        public string wDeptCode {
            get { return _wDeptCode; }
            set {
                _wDeptCode = value;
                OnPropertyChanged("wDeptCode");
            }
        }


        private bool _IsCalled;
        public bool IsCalled {
            get { return _IsCalled; }
            set {
                _IsCalled = value;
                OnPropertyChanged("IsCalled");
            }
        }








        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }
}
