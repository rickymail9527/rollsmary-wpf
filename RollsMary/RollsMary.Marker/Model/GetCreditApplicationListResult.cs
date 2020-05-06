using System.ComponentModel;

namespace RollsMary.Marker.MarkerService {
    public partial class GetCreditApplicationListResult : INotifyPropertyChanged {

        private bool _isSelected;
        public bool IsSelected {
            get {
                return _isSelected;
            }
            set {
                _isSelected = value;
                OnPropertyChanged("IsSelected");
            }
        }

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
