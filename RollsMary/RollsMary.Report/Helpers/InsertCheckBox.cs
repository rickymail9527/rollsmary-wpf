using System.ComponentModel;

namespace RollsMary.Report.Helpers {
    public class InsertCheckBox : InsertBase {
        //   public bool wIsChecked { get; set; }
        private bool __wIsChecked;

        public bool wIsChecked {
            get { return __wIsChecked; }
            set {
                __wIsChecked = value;
                this.OnPropertyChange("wIsChecked");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;
        private void OnPropertyChange(string propertyname) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(propertyname));
            }
        }

    }
}
