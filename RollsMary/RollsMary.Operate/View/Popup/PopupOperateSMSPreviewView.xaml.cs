using RollsMary.Base.View;
namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupOperateSMSPreviewView.
    /// </summary>
    public partial class PopupOperateSMSPreviewView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the ReportPreviewView class.
        /// </summary>
        public PopupOperateSMSPreviewView() {
            InitializeComponent();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateSMSPreview(null);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateSMSPreview(null);
        }
    }
}