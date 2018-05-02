using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for PrivatePlaneTicketBookingLstView.xaml
    /// </summary>
    public partial class BookingPrivatePlaneLstView : BaseCore {

        public BookingPrivatePlaneLstView() {
            this.DataContext = ViewModelLocator.PrivatePlaneTicketBookingLstViewMain(null);
            InitializeComponent();
        }

        public BookingPrivatePlaneLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PrivatePlaneTicketBookingLstViewMain(null);
            InitializeComponent();
        }
    }
}