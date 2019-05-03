using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PlaceCustDtlView : BaseCore {

        public PlaceCustDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceCustDtl(null);
            InitializeComponent();
        }

        public PlaceCustDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceCustDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceCustDtl(null);
        }
    }
}