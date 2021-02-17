using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupCreditControlListV3View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupCreditControlListV3View() {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlListV3(null);
            InitializeComponent();
        }

        public PopupCreditControlListV3View(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlListV3(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlListV3(null);
        }
    }
}