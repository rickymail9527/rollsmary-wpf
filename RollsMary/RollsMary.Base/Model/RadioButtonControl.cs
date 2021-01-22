using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class RadioButtonControl : INotifyPropertyChanged {

        #region Fields

        private bool _wRadioChecked;

        private string _wRadioGroup;

        private string _wRadioContent;

        private string _wValue;

        #endregion Fields

        #region Properties
        public bool wRadioChecked {
            get { return _wRadioChecked; }
            set {
                if (_wRadioChecked != value) {
                    _wRadioChecked = value;
                    OnPropertyChanged("wRadioChecked");
                }
            }
        }

        public string wRadioGroup {
            get { return _wRadioGroup; }
            set {
                if (_wRadioGroup != value) {
                    _wRadioGroup = value;
                    OnPropertyChanged("wRadioGroup");
                }
            }
        }

        public string wRadioContent {
            get { return _wRadioContent; }
            set {
                if (_wRadioContent != value) {
                    _wRadioContent = value;
                    OnPropertyChanged("wRadioContent");
                }
            }
        }

        public string wValue {
            get { return _wValue; }
            set {
                if (_wValue != value) {
                    _wValue = value;
                    OnPropertyChanged("wValue");
                }
            }
        }
        #endregion Properties

        #region Events

        public event PropertyChangedEventHandler PropertyChanged;

        #endregion Events

        #region Event invokers

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

        #endregion Event invokers
    }
}
