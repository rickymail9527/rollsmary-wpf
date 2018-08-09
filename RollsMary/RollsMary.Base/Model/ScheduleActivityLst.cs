
using System;
using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class ScheduleActivityLst : INotifyPropertyChanged {


        private DateTime _wDate;
        public DateTime wDate {
            get { return _wDate; }
            set {
                _wDate = value;
                OnPropertyChanged("wDate");
            }
        }

        private string _wActivityStr;
        public string wActivityStr {
            get { return _wActivityStr; }
            set {
                _wActivityStr = value;
                OnPropertyChanged("wActivityStr");
            }
        }

        private string _wDateDiffStr;
        public string wDateDiffStr {
            get { return _wDateDiffStr; }
            set {
                _wDateDiffStr = value;
                OnPropertyChanged("wDateDiffStr");
            }
        }


        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
