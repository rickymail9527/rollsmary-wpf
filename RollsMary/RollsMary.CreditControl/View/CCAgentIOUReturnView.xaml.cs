using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentIOUReturnView.
    /// </summary>
    public partial class CCAgentIOUReturnView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentIOUReturnView class.
        /// </summary>
        public CCAgentIOUReturnView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUReturn(null);
            InitializeComponent();
        }

        public CCAgentIOUReturnView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUReturn(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentIOUReturn(null);
        }
    }
}