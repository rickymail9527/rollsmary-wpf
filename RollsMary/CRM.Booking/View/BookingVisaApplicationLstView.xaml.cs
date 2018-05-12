using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingVisaApplicationLstView.xaml
    /// </summary>
    public partial class BookingVisaApplicationLstView : BaseCore {

        public BookingVisaApplicationLstView() {
            this.DataContext = ViewModelLocator.BookingVisaApplicationLstViewMain(null);
            InitializeComponent();
        }

        public BookingVisaApplicationLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingVisaApplicationLstViewMain(null);
            InitializeComponent();
        }
    }
}