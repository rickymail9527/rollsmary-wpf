using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class UpdateFerryHelicopterTicketsCostDtlView : BaseCore {

        public UpdateFerryHelicopterTicketsCostDtlView() {
            this.DataContext = ViewModelLocator.UpdateFerryHelicopterTicketsCostDtlViewMain(null);
            InitializeComponent();
        }

        public UpdateFerryHelicopterTicketsCostDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.UpdateFerryHelicopterTicketsCostDtlViewMain(null);
            InitializeComponent();
        }
    }
}