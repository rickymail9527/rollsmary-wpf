using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class FerryTicketPriceDtlView : BaseCore {

        public FerryTicketPriceDtlView() {
            this.DataContext = ViewModelLocator.FerryTicketPriceDtlViewMain(null);
            InitializeComponent();
        }

        public FerryTicketPriceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.FerryTicketPriceDtlViewMain(null);
            InitializeComponent();
        }
    }
}