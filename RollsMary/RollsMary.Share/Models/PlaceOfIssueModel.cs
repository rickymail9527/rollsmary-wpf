using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class PlaceOfIssueModel : INotifyPropertyChanged {

        public string __wCode;

        public string wCode { get { return __wCode; } set { __wCode = value; RaisePropertyChanged("wCode"); } }

        public string __wTitle;

        public string wTitle { get { return __wTitle; } set { __wTitle = value; RaisePropertyChanged("wTitle"); } }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }
    }
}