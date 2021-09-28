using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupCreditControlStoreListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupCreditControlStoreListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlStoreList(null);
            InitializeComponent();
        }

        public PopupCreditControlStoreListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlStoreList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCreditControlStoreList(null);
        }
    }
}