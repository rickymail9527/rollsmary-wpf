using System;
using System.ComponentModel;
using System.Windows.Media;

namespace RollsMary.Share.Models {

    public class Option : INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

        private string __key = "";
        public string Key { get { return __key; } set { __key = value; } }

        private string __title = "";
        public string Title { get { return __title; } set { __title = value; OnPropertyChanged("Title"); } }

        private long? __keyID = null;
        public long? KeyID { get { return __keyID; } set { __keyID = value; } }

        private SolidColorBrush __color = new SolidColorBrush(System.Windows.Media.Color.FromRgb(0, 0, 0));
        public SolidColorBrush Color { get { return __color; } set { __color = value; } }

        private bool __IsSelected;
        public bool IsSelected {
            get {
                return __IsSelected;
            }
            set {
                __IsSelected = value;
                OnPropertyChanged("IsSelected");
            }
        }

        private bool __IsEnabled = true;
        public bool IsEnabled {
            get {
                return __IsEnabled;
            }
            set {
                __IsEnabled = value;
                OnPropertyChanged("IsEnabled");
            }
        }

        private string __wDescr;
        public String wDescr {
            get {
                return __wDescr;
            }
            set {
                __wDescr = value;
                OnPropertyChanged("wDescr");
            }
        }

        public string Icon { get; set; }

        public DateTime? Birthdate { get; set; }

        public SolidColorBrush ColorEnd { get; set; }
    };
}