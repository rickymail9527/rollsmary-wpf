using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CurrencyRateDtl.
    /// </summary>
    public partial class CurrencyRateDtlView : BaseCore {
        public CurrencyRateDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateDtl(null);
            InitializeComponent();
        }

        public CurrencyRateDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CurrencyRateDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CurrencyRateDtl(null);
        }
    }
}