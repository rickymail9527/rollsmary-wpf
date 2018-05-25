using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for PlaceManagementView.xaml
    /// </summary>
    public partial class PlaceManagementView : BaseCore {
        public PlaceManagementView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceManagement(null);
            InitializeComponent();
        }
        public PlaceManagementView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceManagement(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceManagement(null);
        }
    }
}
