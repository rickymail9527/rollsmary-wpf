namespace CRM.Booking.BookingService {
    public partial class GetCashTransferRefund_RefNoResult {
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
    }
}
