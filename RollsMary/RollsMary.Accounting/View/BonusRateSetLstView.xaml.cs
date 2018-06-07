using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for BonusRateSetLstView.xaml
    /// </summary>
    public partial class BonusRateSetLstView : BaseCore {
        public BonusRateSetLstView() {
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetLst(null);
            InitializeComponent();
        }

        public BonusRateSetLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusRateSetLst(null);
        }
    }
}
