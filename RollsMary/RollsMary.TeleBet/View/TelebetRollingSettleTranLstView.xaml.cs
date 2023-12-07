using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetRollingSettleTranLstView.xaml
    /// </summary>
    public partial class TelebetRollingSettleTranLstView : BaseCore {
        public TelebetRollingSettleTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleTranLst(null);
            InitializeComponent();
        }

        public TelebetRollingSettleTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingSettleTranLst(null);
        }
    }
}
