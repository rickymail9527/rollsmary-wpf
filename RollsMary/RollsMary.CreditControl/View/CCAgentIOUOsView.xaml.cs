using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentIOUOsView.
    /// </summary>
    public partial class CCAgentIOUOsView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentIOUOsView class.
        /// </summary>
        public CCAgentIOUOsView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUOs(null);
            InitializeComponent();
        }

        public CCAgentIOUOsView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUOs(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentIOUOs(null);
        }
    }
}