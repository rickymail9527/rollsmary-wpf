using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class FerryTicketPriceLstView : BaseCore {

        public FerryTicketPriceLstView() {
            this.DataContext = ViewModelLocator.FerryTicketPriceLstViewMain(null);
            InitializeComponent();
        }

        public FerryTicketPriceLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.FerryTicketPriceLstViewMain(null);
            InitializeComponent();
        }
    }
}