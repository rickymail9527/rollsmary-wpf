using RollsMary.Base.View;

namespace RollsMary.Place.View.PopUp {
    /// <summary>
    /// Interaction logic for PopUpCustomerAddTravelView.xaml
    /// </summary>
    public partial class PopUpCustomerAddTravelView : BaseCore {
        public PopUpCustomerAddTravelView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.PopUpCustomerAddTravel(null);
            InitializeComponent();
        }

        public PopUpCustomerAddTravelView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.PopUpCustomerAddTravel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpCustomerAddTravel(null);
        }
    }
}
