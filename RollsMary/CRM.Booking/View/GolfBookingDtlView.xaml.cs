using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class GolfBookingDtlView : BaseCore {

        public GolfBookingDtlView() {
            this.DataContext = ViewModelLocator.GolfBookingDtlViewMain(null);
            InitializeComponent();
        }

        public GolfBookingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.GolfBookingDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
