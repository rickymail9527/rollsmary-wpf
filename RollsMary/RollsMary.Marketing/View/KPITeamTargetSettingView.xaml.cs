using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for KPIReturnMCommisionSettingView.xaml
    /// </summary>

    public partial class KPITeamTargetSettingView : BaseCore {
        public KPITeamTargetSettingView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPITeamTargetSettingView(null);
            InitializeComponent();
        }

        public KPITeamTargetSettingView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPITeamTargetSettingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPITeamTargetSettingView(null);
        }

    }
}
