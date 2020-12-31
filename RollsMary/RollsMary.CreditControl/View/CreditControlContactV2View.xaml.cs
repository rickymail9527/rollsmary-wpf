using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlContactView.
    /// </summary>
    public partial class CreditControlContactV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlContactView class.
        /// </summary>
        public CreditControlContactV2View() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlContactV2(null);
            InitializeComponent();
        }

        public CreditControlContactV2View(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlContactV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlContactV2(null);
        }
    }
}