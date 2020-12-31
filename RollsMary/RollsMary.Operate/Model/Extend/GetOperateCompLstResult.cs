
namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateCompLstResult {
        private string _wUpdCName;
        public string wUpdCName {
            get { return _wUpdCName; }
            set {
                _wUpdCName = value;
                RaisePropertyChanged("wUpdCName");
            }
        }

        private string _wIsSelected;
        public string wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }

        public decimal wCreditBalance {
            get { return (wCredit ?? 0) + wCreditBalHKD ?? 0; }
        }
    }
}
