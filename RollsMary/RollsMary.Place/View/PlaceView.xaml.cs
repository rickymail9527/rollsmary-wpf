using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PlaceView : BaseCore {

        public PlaceView() {
            this.DataContext = ViewModel.ViewModelLocator.Place(null);
            InitializeComponent();
        }

        public PlaceView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.Place(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.Place(null);
        }
    }
}