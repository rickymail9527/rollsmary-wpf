using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentDtlLogChangeView.xaml
    /// </summary>
    public partial class PopupAgentDtlLogChangeView : BaseCore {

        public PopupAgentDtlLogChangeView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupAgentDtlLogChangeView(null);
            InitializeComponent();
        }

        public PopupAgentDtlLogChangeView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupAgentDtlLogChangeView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentDtlLogChangeView(null);
        }
    }
}
