using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingFerryLstView.xaml
    /// </summary>
    public partial class BookingFerryLstView : BaseCore {

        public BookingFerryLstView() {
            this.DataContext = ViewModelLocator.BookingFerryLstViewMain(null);
            InitializeComponent();
        }

        public BookingFerryLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingFerryLstViewMain(null);
            InitializeComponent();
        }
    }
}