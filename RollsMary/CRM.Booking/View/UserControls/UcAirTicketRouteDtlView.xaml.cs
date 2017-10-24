using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View.UserControls {

    /// <summary>
    /// Interaction logic for UcPassangerInfo.xaml
    /// </summary>
    public partial class UcAirTicketRouteDtlView : BaseCore {

        public UcAirTicketRouteDtlView() {
            this.DataContext = ViewModelLocator.UcAirTicketRouteDtlViewMain(null);
            InitializeComponent();
        }

        public UcAirTicketRouteDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.UcAirTicketRouteDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}