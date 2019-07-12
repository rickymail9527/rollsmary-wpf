using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelebetAdjustRollingView.xaml
    /// </summary>
    public partial class SCMv3TelebetAdjustRollingView : BaseCore {
        public SCMv3TelebetAdjustRollingView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetAdjustRolling(null);
            InitializeComponent();
        }

        public SCMv3TelebetAdjustRollingView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetAdjustRolling(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetAdjustRolling(null);
        }
    }
}
