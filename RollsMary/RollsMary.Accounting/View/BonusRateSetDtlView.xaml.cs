using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for BonusRateSetDtlView.xaml
    /// </summary>
    public partial class BonusRateSetDtlView : BaseCore {
        public BonusRateSetDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetDtl(null);
            InitializeComponent();
        }

        public BonusRateSetDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetDtl(null);
        }
    }
}
