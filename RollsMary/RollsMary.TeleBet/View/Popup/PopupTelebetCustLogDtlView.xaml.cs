using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupTelebetCustLogDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirm class.
        /// </summary>
        public PopupTelebetCustLogDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetCustLogDtl(null);
            InitializeComponent();
        }

        public PopupTelebetCustLogDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetCustLogDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetCustLogDtl(null);
        }

    }
}