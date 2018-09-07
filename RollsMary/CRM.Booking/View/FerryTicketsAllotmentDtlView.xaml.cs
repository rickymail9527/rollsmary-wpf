using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class FerryTicketsAllotmentDtlView : BaseCore {

        public FerryTicketsAllotmentDtlView() {
            this.DataContext = ViewModelLocator.FerryTicketsAllotmentDtlViewMain(null);
            InitializeComponent();
        }

        public FerryTicketsAllotmentDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.FerryTicketsAllotmentDtlViewMain(null);
            InitializeComponent();
        }
    }
}