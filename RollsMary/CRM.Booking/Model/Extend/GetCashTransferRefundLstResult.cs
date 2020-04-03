namespace CRM.Booking.BookingService {
    public partial class GetCashTransferRefundLstResult {
        private bool _wIsForProcessing;

        public bool wIsForProcessing {
            get {
                return _wIsForProcessing;
            }

            set {
                _wIsForProcessing = value;
                RaisePropertyChanged("IsForProcessing");
            }
        }

        private bool _wHasProcessed;

        public bool wHasProcessed {
            get {
                return _wHasProcessed;
            }

            set {
                _wHasProcessed = value;
                RaisePropertyChanged("HasProcessed");
            }
        }

        private string _RecordState = "N";

        public string RecordState {
            get { return _RecordState ?? "N"; }

            set {
                _RecordState = value;
                RaisePropertyChanged("RecordState");
            }
        }

        private decimal _wFormatAmount;

        public decimal wFormatAmount {
            get {
                return _wFormatAmount;
            }

            set {
                _wFormatAmount = value;
                RaisePropertyChanged("wFormatAmount");
            }
        }



    }
}
