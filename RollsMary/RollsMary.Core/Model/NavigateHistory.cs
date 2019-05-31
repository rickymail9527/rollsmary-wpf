using System;
using RollsMary.Base.View;
using System.ComponentModel;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Core.Model {

    public class NavigateHistory : INotifyPropertyChanged {
        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        private string __itemKey = "";
        public string ItemKey {
            get { return __itemKey; }
            set { __itemKey = value; }
        }

        private string __titleName = "";
        public string TitleName {
            get { return __titleName; }
            set { __titleName = value; RaisePropertyChanged("TitleName"); }
        }

        public DateTime LastUpdateTime = DateTime.UtcNow.AddHours(8);

        private DateTime __lastActiveTime = DateTime.UtcNow.AddHours(8);
        public DateTime LastActiveTime {
            get { return __lastActiveTime; }
            set { __lastActiveTime = value; RaisePropertyChanged("LastActiveTimeStr"); }
        }

        public string LastActiveTimeStr {
            get { return __lastActiveTime.ToString(ConstantString.STR_DATETIME);  }
        }

        private int __seq = 0;
        public int Seq {
            get { return __seq; }
            set { __seq = value; RaisePropertyChanged("Seq"); }
        }

        private bool __isPopup = false;
        public bool IsPopup {
            get { return __isPopup; }
            set { __isPopup = value; RaisePropertyChanged("IsPopup"); }
        }

        private string __rtnToken = "";
        public string RtnToken {
            get { return __rtnToken; }
            set { __rtnToken = value;  RaisePropertyChanged("RtnToken"); }
        }

        private BaseCore __view = null;
        public BaseCore View {
            get { return __view; }
            set { __view = value; RaisePropertyChanged("View"); }
        }

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new PropertyChangedEventArgs(propertyName));
            }
        }
    }
}