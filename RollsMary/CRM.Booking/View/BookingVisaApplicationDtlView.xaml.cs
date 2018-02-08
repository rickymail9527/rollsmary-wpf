using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingVisaApplicationDtlView.xaml
    /// </summary>
    public partial class BookingVisaApplicationDtlView : BaseCore {

        public BookingVisaApplicationDtlView() {
            this.DataContext = ViewModelLocator.BookingVisaApplicationDtlViewMain(null);
            InitializeComponent();
        }

        public BookingVisaApplicationDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingAirTicketDtlViewMain(null);
            InitializeComponent();
        }
    }
}