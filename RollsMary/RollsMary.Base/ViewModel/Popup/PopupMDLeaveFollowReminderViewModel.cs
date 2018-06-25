namespace RollsMary.Base.ViewModel.Popup {
    public class PopupMDLeaveFollowReminderViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupMDLeaveFollowReminderViewModel>(TypeKey);
        }
    }
}
