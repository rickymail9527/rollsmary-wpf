using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for CCAgentIOUOsView.
    /// </summary>
    public partial class PlaceIOUView : BaseCore {

        public PlaceIOUView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceIOU(null);
            InitializeComponent();
        }

        public PlaceIOUView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceIOU(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceIOU(null);
        }
    }
}