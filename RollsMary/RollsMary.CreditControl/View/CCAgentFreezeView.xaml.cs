using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentFreezeView.
    /// </summary>
    public partial class CCAgentFreezeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentFreezeView class.
        /// </summary>
        public CCAgentFreezeView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentFreeze(null);
            InitializeComponent();
        }

        public CCAgentFreezeView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentFreeze(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentFreeze(null);
        }
    }
}