
namespace RollsMary.Marketing.MarketingService {

    public partial class GetEAgentMDCompInfoResult {



        private string _RecordState = "N";

        public string RecordState {

            get {

                return _RecordState;
            }
            set {
                _RecordState = value;
                RaisePropertyChanged("RecordState");
            }
        }

    }
}

