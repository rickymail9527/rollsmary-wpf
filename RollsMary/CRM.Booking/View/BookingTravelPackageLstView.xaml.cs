using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingTravelPackageLstView.xaml
    /// </summary>
    public partial class BookingTravelPackageLstView : BaseCore {

        public BookingTravelPackageLstView() {
            this.DataContext = ViewModelLocator.BookingTravelPackageLstViewMain(null);
            InitializeComponent();
        }

        public BookingTravelPackageLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingTravelPackageLstViewMain(null);
            InitializeComponent();
        }
    }
}