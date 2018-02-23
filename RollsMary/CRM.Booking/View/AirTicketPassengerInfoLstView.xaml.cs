using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for AirTicketPassengerInfoLstView.xaml
    /// </summary>
    public partial class AirTicketPassengerInfoLstView : BaseCore {

        public AirTicketPassengerInfoLstView() {
            this.DataContext = ViewModelLocator.AirTicketPassengerInfoLstViewMain(null);
            InitializeComponent();
        }

        public AirTicketPassengerInfoLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.AirTicketPassengerInfoLstViewMain(null);
            InitializeComponent();
        }
    }
}