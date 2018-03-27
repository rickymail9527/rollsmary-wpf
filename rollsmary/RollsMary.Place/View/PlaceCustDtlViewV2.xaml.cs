using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for PopUpCustomeInfoView.xaml
    /// </summary>
    public partial class PlaceCustDtlViewV2 : BaseCore {
        public PlaceCustDtlViewV2() {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceCustDtlV2(null);
            InitializeComponent();
        }

        public PlaceCustDtlViewV2(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceCustDtlV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceCustDtlV2(null);
        }
    }
}
