using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for PlaceRemarkView.
    /// </summary>
    public partial class PlaceRemarkView : BaseCore {

        public PlaceRemarkView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemark(null);
            InitializeComponent();
        }

        public PlaceRemarkView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemark(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemark(null);
        }
    }
}