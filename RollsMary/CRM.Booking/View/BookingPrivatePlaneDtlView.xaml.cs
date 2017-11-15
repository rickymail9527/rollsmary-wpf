using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingPrivatePlaneDtlView : BaseCore {

        public BookingPrivatePlaneDtlView() {
            this.DataContext = ViewModelLocator.BookingPrivatePlaneDtlViewModel(null);
            InitializeComponent();
        }

        public BookingPrivatePlaneDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingPrivatePlaneDtlViewModel(null);
            InitializeComponent();
        }
    }
}