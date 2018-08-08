using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.VIP.Model {
    public class GetVIPRealTimeWorkHdrModel : INotifyPropertyChanged {

        private long _RowId;
        public long RowId {
            get { return _RowId; }
            set {
                _RowId = value;
                OnPropertyChanged("RowId");
            }
        }

        private DateTime _wDate;
        public DateTime wDate {
            get { return _wDate; }
            set {
                _wDate = value;
                OnPropertyChanged("wDate");
            }
        }

        private long _wUsrRId;
        public long wUsrRId {
            get { return _wUsrRId; }
            set {
                _wUsrRId = value;
                OnPropertyChanged("wUsrRId");
            }
        }
        private string _wUsrId;
        public string wUsrId {
            get { return _wUsrId; }
            set {
                _wUsrId = value;
                OnPropertyChanged("wUsrId");
            }
        }

        private string _wUsrName;
        public string wUsrName {
            get { return _wUsrName; }
            set {
                _wUsrName = value;
                OnPropertyChanged("wUsrName");
            }
        }

        private long _wTeamRid;
        public long wTeamRid {
            get { return _wTeamRid; }
            set {
                _wTeamRid = value;
                OnPropertyChanged("wTeamRid");
            }
        }

        private string _wTeamName;
        public string wTeamName {
            get { return _wTeamName; }
            set {
                _wTeamName = value;
                OnPropertyChanged("wTeamName");
            }
        }

        private bool _IsShowLog = false;
        public bool IsShowLog {
            get { return _IsShowLog; }
            set {
                _IsShowLog = value;
                OnPropertyChanged("IsShowLog");
            }
        }

        private List<GetVIPRealTimeWorkRecordListResult> _GetVIPRealTimeWorkRecordList = new List<GetVIPRealTimeWorkRecordListResult>();
        public List<GetVIPRealTimeWorkRecordListResult> GetVIPRealTimeWorkRecordList {
            get {

                return _GetVIPRealTimeWorkRecordList;
            }
            set {
                _GetVIPRealTimeWorkRecordList = value;
                OnPropertyChanged("GetVIPRealTimeWorkRecordList");
            }
        }




        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }


}
