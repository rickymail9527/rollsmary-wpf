using RollsMary.Base.View;


namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRequestRemark
    /// </summary>
    public partial class PopupRollingCentreAgentRelateLogView : BaseCore {
        public PopupRollingCentreAgentRelateLogView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreAgentRelateLog(null);
            InitializeComponent();
        }

        public PopupRollingCentreAgentRelateLogView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreAgentRelateLog(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreAgentRelateLog(null);
        }
    }
}
