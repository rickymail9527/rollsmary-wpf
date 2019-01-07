using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View.UserControls {

    /// <summary>
    /// Interaction logic for ucPassengerInfoView.xaml
    /// </summary>
    public partial class UcPassengerInfoView : BaseCore {

        public UcPassengerInfoView() {
            this.DataContext = ViewModelLocator.UcPassengerInfoViewMain(null);
            InitializeComponent();
        }
    }
}