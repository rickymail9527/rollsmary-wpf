using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingTravelPackageDtlView.xaml
    /// </summary>
    public partial class BookingTravelPackageDtlView : BaseCore {

        public BookingTravelPackageDtlView() {
            this.DataContext = ViewModelLocator.BookingTravelPackageDtlViewMain(null);
            InitializeComponent();
        }

        public BookingTravelPackageDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingTravelPackageDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}