namespace RollsMary.Agent.AgentService {
    public partial class GetProfileAgent_BPlayDtlListResult {
        public decimal? wMarker_MaxRateBinding {
            get {
                return this.wMarker_MaxRate;
            }
            set {
                wMarker_MaxRate = value;
                if (value != null) {
                    this.wMarker_MaxRateDefault = "-";
                    RaisePropertyChanged("wMarker_MaxRateDefault");
                }
            }
        }

        public decimal? wCash_MaxRateBinding {
            get {
                return this.wCash_MaxRate;
            }
            set {
                wCash_MaxRate = value;
                if (value != null) {
                    this.wCash_MaxRateDefault = "-";
                    RaisePropertyChanged("wCash_MaxRateDefault");
                }
            }
        }
    }
}
