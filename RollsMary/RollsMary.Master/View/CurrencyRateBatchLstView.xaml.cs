using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class CurrencyRateBatchLstView : BaseCore {

        public CurrencyRateBatchLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateLstBatch(null);
            InitializeComponent();
        }

        public CurrencyRateBatchLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateLstBatch(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CurrencyRateLstBatch(null);
        }
    }
}