using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class CurrencyRateLstView : BaseCore {

        public CurrencyRateLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateLst(null);
            InitializeComponent();
        }

        public CurrencyRateLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CurrencyRateLst(null);
        }
    }
}