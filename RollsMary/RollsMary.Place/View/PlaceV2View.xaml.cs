using RollsMary.Base.View;


namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for PlaceV2View.xaml
    /// </summary>
    public partial class PlaceV2View : BaseCore {
        public PlaceV2View() {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceV2(null);
            InitializeComponent();
        }

        public PlaceV2View(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.PlaceV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceV2(null);
        }
    }
}
