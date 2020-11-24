using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    public partial class PopupAgentPrintCardView : BaseCore {

        public PopupAgentPrintCardView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentPrintCard(null);
            InitializeComponent();
        }

        public PopupAgentPrintCardView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentPrintCard(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentPrintCard(null);
        }
    }
}