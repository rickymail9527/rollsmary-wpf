namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateCompDtlResult {

        private string _wUpdCName;
        public string wUpdCName {
            get { return _wUpdCName; }
            set {
                _wUpdCName = value;
                RaisePropertyChanged("wUpdCName");
            }
        }
        private string _wAgentCode_Display;
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set {
                _wAgentCode_Display = value;
                RaisePropertyChanged("wAgentCode_Display");
            }
        }
    }
}
