using RollsMary.Base.View;


namespace RollsMary.Master.View {
    public partial class TeamTargetSettingView : BaseCore {
        public TeamTargetSettingView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.TeamTargetSetting(null);
            InitializeComponent();
        }
        public TeamTargetSettingView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.TeamTargetSetting(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamTargetSetting(null);
        }
    }
}
