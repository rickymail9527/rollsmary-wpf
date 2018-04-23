namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Interaction logic forPopupScheduleInfo.xaml
    /// </summary>
    public partial class PopupScheduleInfoView : BaseCore {

        public PopupScheduleInfoView() {
            InitializeComponent();
            this.DataContext = ViewModel.ViewModelLocator.PopupScheduleInfo(null);
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupScheduleInfo(null);
        }
    }
}