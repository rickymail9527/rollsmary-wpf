using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class ScheduleLocationLst : INotifyPropertyChanged {


        private string _wLocationName;
        public string wLocationName {
            get { return _wLocationName; }
            set {
                _wLocationName = value;
                OnPropertyChanged("wLocationName");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
