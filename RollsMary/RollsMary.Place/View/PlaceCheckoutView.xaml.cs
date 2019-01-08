using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PlaceCheckoutView : BaseCore {

        public PlaceCheckoutView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceCheckout(null);
            InitializeComponent();
        }

        public PlaceCheckoutView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceCheckout(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceCheckout(null);
        }
    }
}