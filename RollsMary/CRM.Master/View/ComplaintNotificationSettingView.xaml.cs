using RollsMary.Base.View;



namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ComplaintNotificationSettingView.xaml
    /// </summary>
    public partial class ComplaintNotificationSettingView : BaseCore {
        public ComplaintNotificationSettingView() {
            this.DataContext = ViewModel.ViewModelLocator.ComplaintNotificationSettingViewMain(null);
            InitializeComponent();
        }

        public ComplaintNotificationSettingView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ComplaintNotificationSettingViewMain(pKey);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ComplaintNotificationSettingViewMain(null);
        }
    }
}
