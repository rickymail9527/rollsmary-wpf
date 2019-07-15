using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class SMSResultModel : INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged;

        //Copied from somewhere, but I think is better create SMSBaseModel instead of object
        private List<object> __SMSDataList = new List<object>();

        public List<object> SMSDataList {
            get { return __SMSDataList; }
            set { __SMSDataList = value; RaisePropertyChanged("SMSDataList"); }
        }

        private List<FieldModel> __fieldModelList = new List<FieldModel>();

        public List<FieldModel> FieldModelList {
            get { return __fieldModelList; }
            set { __fieldModelList = value; RaisePropertyChanged("FieldModelList"); }
        }

        private void RaisePropertyChanged(string propertyName) {
            PropertyChangedEventHandler propertyChanged = PropertyChanged;
            if (propertyChanged != null)
                propertyChanged(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}