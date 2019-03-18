using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    public partial class PopupDLAgentExpCreditListView : BaseCore {
        public PopupDLAgentExpCreditListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupDLAgentExpCreditList(null);
            InitializeComponent();
        }
        public PopupDLAgentExpCreditListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupDLAgentExpCreditList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupDLAgentExpCreditList(null);
        }
    }
}
