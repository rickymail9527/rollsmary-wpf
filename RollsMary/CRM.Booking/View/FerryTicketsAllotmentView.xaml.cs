using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class FerryTicketsAllotmentView : BaseCore {

        public FerryTicketsAllotmentView() {
            this.DataContext = ViewModelLocator.FerryTicketsAllotmentViewMain(null);
            InitializeComponent();
        }

        public FerryTicketsAllotmentView(string pKey = null) {
            this.DataContext = ViewModelLocator.FerryTicketsAllotmentViewMain(null);
            InitializeComponent();
        }
    }
}