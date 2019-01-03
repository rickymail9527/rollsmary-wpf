using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class mCRMLookupModel : INotifyPropertyChanged {
        public string __wType;
        public string wType { get { return __wType; } set { __wType = value; RaisePropertyChanged("wType"); } }

        public string __wCode;
        public string wCode { get { return __wCode; } set { __wCode = value; RaisePropertyChanged("wCode"); } }

        public string __wParentCode;
        public string wParentCode { get { return __wParentCode; } set { __wParentCode = value; RaisePropertyChanged("wParentCode"); } }

        public string __wLangCd;
        public string wLangCd { get { return __wLangCd; } set { __wLangCd = value; RaisePropertyChanged("wLangCd"); } }

        public int __wSeqNo;
        public int wSeqNo { get { return __wSeqNo; } set { __wSeqNo = value; RaisePropertyChanged("wSeqNo"); } }

        public string __wTitle;
        public string wTitle { get { return __wTitle; } set { __wTitle = value; RaisePropertyChanged("wTitle"); } }

        public string __wDescr = "";
        public string wDescr { get { return __wDescr; } set { __wDescr = value; RaisePropertyChanged("wDescr"); } }

        public bool __wIsSelected;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }

        public char __wStatus;
        public char wStatus { get { return __wStatus; } set { __wStatus = value; RaisePropertyChanged("wStatus"); } }

        private char __wCanEdit;
        public char wCanEdit { get { return __wCanEdit; } set { __wCanEdit = value; RaisePropertyChanged("wCanEdit"); } }

        private char __wCanSelect;
        public char wCanSelect { get { return __wCanSelect; } set { __wCanSelect = value; RaisePropertyChanged("wCanSelect"); } }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }
    }
}