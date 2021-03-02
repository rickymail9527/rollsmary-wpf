using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlContactView.
    /// </summary>
    public partial class CreditControlContactView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlContactView class.
        /// </summary>
        public CreditControlContactView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlContact(null);
            InitializeComponent();
        }

        public CreditControlContactView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlContact(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlContact(null);
        }
    }
}