using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetRollingSettleProcessView.xaml
    /// </summary>
    public partial class TelebetRollingSettleProcessView : BaseCore {
        public TelebetRollingSettleProcessView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleProcess(null);
            InitializeComponent();
        }

        public TelebetRollingSettleProcessView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleProcess(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleProcess(null);
        }
    }
}
