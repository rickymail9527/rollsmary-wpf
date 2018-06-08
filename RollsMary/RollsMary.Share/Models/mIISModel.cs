using System;
using System.ComponentModel;

namespace RollsMary.Share.Models {
    public class mIISModel : INotifyPropertyChanged {
        private long __RowID;
        public long RowID {
            get { return __RowID; }
            set {
                __RowID = value;
                RaisePropertyChanged("RowID");
            }
        }

        private string __wAddress;
        public string wAddress {
            get { return __wAddress; }
            set {
                __wAddress = value;
                RaisePropertyChanged("wAddress");
            }
        }

        private char __wHQ;
        public char wHQ {
            get { return __wHQ; }
            set {
                __wHQ = value;
                RaisePropertyChanged("wHQ");
            }
        }

        private char __wMaster;
        public char wMaster {
            get { return __wMaster; }
            set {
                __wMaster = value;
                RaisePropertyChanged("wMaster");
            }
        }

        private char __wSlave;
        public char wSlave {
            get { return __wSlave; }
            set {
                __wSlave = value;
                RaisePropertyChanged("wSlave");
            }
        }

        private char __wIsOnline;
        public char wIsOnline {
            get { return __wIsOnline; }
            set {
                __wIsOnline = value;
                RaisePropertyChanged("wIsOnline");
            }
        }

        private DateTime __wLastCheckDateTime;
        public DateTime wLastCheckDateTime {
            get { return __wLastCheckDateTime; }
            set {
                __wLastCheckDateTime = value;
                RaisePropertyChanged("wLastCheckDateTime");
            }
        }

        private DateTime __wLastOfflineDateTime;
        public DateTime wLastOfflineDateTime {
            get { return __wLastOfflineDateTime; }
            set {
                __wLastOfflineDateTime = value;
                RaisePropertyChanged("wLastOfflineDateTime");
            }
        }

        private string __wSignalRURL;
        public string wSignalRURL {
            get { return __wSignalRURL; }
            set {
                __wSignalRURL = value;
                RaisePropertyChanged("wSignalRURL");
            }
        }

        private int __wCompNo;
        public int wCompNo {
            get { return __wCompNo; }
            set {
                __wCompNo = value;
                RaisePropertyChanged("wCompNo");
            }
        }

        private string __wCageCodeIn;
        public string wCageCodeIn {
            get { return __wCageCodeIn; }
            set {
                __wCageCodeIn = value;
                RaisePropertyChanged("wCageCodeIn");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }
    }
}
