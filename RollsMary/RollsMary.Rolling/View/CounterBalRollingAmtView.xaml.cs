using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for BuyChipDtlView.xaml
    /// </summary>
    public partial class CounterBalRollingAmtView : BaseCore {
        public CounterBalRollingAmtView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalRollingAmt(null);
            InitializeComponent();
        }

        public CounterBalRollingAmtView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalRollingAmt(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterBalRollingAmt(null);
        }
    }
}
