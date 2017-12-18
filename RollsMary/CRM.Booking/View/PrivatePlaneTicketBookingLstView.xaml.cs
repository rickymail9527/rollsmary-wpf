using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for PrivatePlaneTicketBookingLstView.xaml
    /// </summary>
    public partial class PrivatePlaneTicketBookingLstView : BaseCore {

        public PrivatePlaneTicketBookingLstView() {
            this.DataContext = ViewModelLocator.PrivatePlaneTicketBookingLstViewMain(null);
            InitializeComponent();
        }

        public PrivatePlaneTicketBookingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PrivatePlaneTicketBookingLstViewMain(null);
            InitializeComponent();
        }
    }
}