using RollsMary.Base.View;

namespace RollsMary.Place.View.PopUp {
    /// <summary>
    /// Interaction logic for PopUpCustomerTravelMeetUp.xaml
    /// </summary>
    public partial class PopUpCustomerTravelMeetUpView : BaseCore {
        public PopUpCustomerTravelMeetUpView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.PopUpCustomerTravelMeetUp(null);
            InitializeComponent();
        }

        public PopUpCustomerTravelMeetUpView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.PopUpCustomerTravelMeetUp(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpCustomerTravelMeetUp(null);
        }
    }
}
