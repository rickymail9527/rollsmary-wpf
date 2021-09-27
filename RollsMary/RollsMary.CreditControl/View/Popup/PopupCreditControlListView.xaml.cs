using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupCreditControlListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupCreditControlListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlList(null);
            InitializeComponent();
        }

        public PopupCreditControlListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlList(null);
        }
    }
}