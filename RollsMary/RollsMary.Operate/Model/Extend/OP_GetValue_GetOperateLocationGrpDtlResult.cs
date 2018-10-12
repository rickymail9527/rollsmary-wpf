
namespace RollsMary.Operate.OperateDbService {
    public partial class OP_GetValue_GetOperateLocationGrpDtlResult {
        private long _wLocationGrpRid;
        public long wLocationGrpRid {
            get { return _wLocationGrpRid; }
            set {
                _wLocationGrpRid = value;
                RaisePropertyChanged("wLocationGrpRid");
            }
        }

        private string _wLocation;
        public string wLocation {
            get { return _wLocation; }
            set {
                _wLocation = value;
                RaisePropertyChanged("wLocation");
            }
        }
    }
}
