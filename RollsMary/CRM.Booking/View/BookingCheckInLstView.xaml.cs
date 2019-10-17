using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingCheckInLstView.xaml
    /// </summary>
    public partial class BookingCheckInLstView : BaseCore {

        public BookingCheckInLstView() {
            this.DataContext = ViewModelLocator.BookingCheckInLstViewMain(null);
            InitializeComponent();
        }

        public BookingCheckInLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingCheckInLstViewMain(null);
            InitializeComponent();
        }
    }
}