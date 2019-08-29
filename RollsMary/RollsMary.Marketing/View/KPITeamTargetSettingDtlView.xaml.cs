using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Description for RoleTargetDtl.
    /// </summary>
    public partial class KPITeamTargetSettingDtlView : BaseCore {
        public KPITeamTargetSettingDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPITeamTargetSettingDtlView(null);
            InitializeComponent();
        }

        public KPITeamTargetSettingDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPITeamTargetSettingDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.KPITeamTargetSettingDtlView(null);
        }

        private void NumberValidationTextBox(object sender, System.Windows.Input.TextCompositionEventArgs e) {

        }
    }
}
