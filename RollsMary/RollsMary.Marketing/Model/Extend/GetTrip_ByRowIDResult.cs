using System;

namespace RollsMary.Marketing.MarketingService {
    public partial class GetTrip_ByRowIDResult {
        private DateTime? _wStartDateTimeNull;
        public DateTime? wStartDateTimeNull {
            get { return _wStartDateTimeNull; }
            set {
                _wStartDateTimeNull = value;
                if (_wStartDateTimeNull != null) {
                    wStartDateTime = _wStartDateTimeNull.Value;
                }
                RaisePropertyChanged("wStartDateTimeNull");
            }
        }

        private DateTime? _wEndDateTimeNull;
        public DateTime? wEndDateTimeNull {
            get { return _wEndDateTimeNull; }
            set {
                _wEndDateTimeNull = value;
                if (_wEndDateTimeNull != null) {
                    wEndDateTime = _wEndDateTimeNull.Value;
                }
                RaisePropertyChanged("wEndDateTimeNull");
            }
        }
    }
}
