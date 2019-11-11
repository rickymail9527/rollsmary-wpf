using RollsMary.Base.View;

namespace RollsMary.Marketing.View.Popup {
    /// <summary>
    /// Interaction logic for PopUpMDAgentCompInfoView.xaml
    /// </summary>
    public partial class PopUpMDAgentCompInfoView : BaseCore {
        public PopUpMDAgentCompInfoView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentCompInfoView(null);
            InitializeComponent();
        }

        public PopUpMDAgentCompInfoView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentCompInfoView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentCompInfoView(null);
        }
    }
}
