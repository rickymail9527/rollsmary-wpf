using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for UpdateFerryHelicopterTicketsCostLstView.xaml
    /// </summary>
    public partial class UpdateFerryHelicopterTicketsCostLstView : BaseCore {

        public UpdateFerryHelicopterTicketsCostLstView() {
            this.DataContext = ViewModelLocator.UpdateFerryHelicopterTicketsCostLstViewModelMain(null);
            InitializeComponent();
        }

        public UpdateFerryHelicopterTicketsCostLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.UpdateFerryHelicopterTicketsCostLstViewModelMain(null);
            InitializeComponent();
        }
    }
}