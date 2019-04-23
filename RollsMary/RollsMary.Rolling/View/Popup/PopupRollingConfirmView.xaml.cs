using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupRollingConfirmView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirm class.
        /// </summary>
        public PopupRollingConfirmView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingConfirm(null);
            InitializeComponent();
        }

        public PopupRollingConfirmView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingConfirm(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingConfirm(null);
        }
    }
}