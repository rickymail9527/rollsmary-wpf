using RollsMary.Base.View;

namespace RollsMary.Marketing.View.PopUp {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PopUpMDAgentInfoDtlCefView : BaseCore {

        public PopUpMDAgentInfoDtlCefView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentInfoDtlCefView(null);
            InitializeComponent();
        }

        public PopUpMDAgentInfoDtlCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentInfoDtlCefView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentInfoDtlCefView(null);
        }
    }
}