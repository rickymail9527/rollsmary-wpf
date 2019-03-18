using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class IVRDirectCallingModel : INotifyPropertyChanged {

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                _wAgentCodeIn = value;
                OnPropertyChanged("wAgentCodeIn");
            }
        }

        private string _wDisplayName;
        public string wDisplayName {
            get { return _wDisplayName; }
            set {
                _wDisplayName = value;
                OnPropertyChanged("wDisplayName");
            }
        }

        private string _wDialCode;
        public string wDialCode {
            get { return _wDialCode; }
            set {
                _wDialCode = value;
                OnPropertyChanged("wDialCode");
            }
        }

        private string _wTel;
        public string wTel {
            get { return _wTel; }
            set {
                _wTel = value;
                OnPropertyChanged("wTel");
            }
        }

        private string _wDeptName;
        public string wDeptName {
            get { return _wDeptName; }
            set {
                _wDeptName = value;
                OnPropertyChanged("wDeptName");
            }
        }


        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }
}

