using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for UcPassengerInfoLstView.xaml
    /// </summary>
    public partial class UcPassengerInfoLstView : BaseCore {

        public UcPassengerInfoLstView() {
            this.DataContext = ViewModelLocator.UcPassengerInfoLstViewMain(null);
            InitializeComponent();
        }

        public UcPassengerInfoLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.UcPassengerInfoLstViewMain(null);
            InitializeComponent();
        }
    }
}