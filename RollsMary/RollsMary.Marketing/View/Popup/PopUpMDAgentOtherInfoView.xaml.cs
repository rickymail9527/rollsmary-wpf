using RollsMary.Base.View;

namespace RollsMary.Marketing.View.Popup {
    /// <summary>
    /// Interaction logic for PopUpMDAgentCompInfoView.xaml
    /// </summary>
    public partial class PopUpMDAgentOtherInfoView : BaseCore {
        public PopUpMDAgentOtherInfoView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentOtherInfoView(null);
            InitializeComponent();
        }

        public PopUpMDAgentOtherInfoView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentOtherInfoView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpMDAgentOtherInfoView(null);
        }
    }
}
