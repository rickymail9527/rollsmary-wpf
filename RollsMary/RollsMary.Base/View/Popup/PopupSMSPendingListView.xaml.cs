namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSMSPreviewView.xaml
    /// </summary>
    public partial class PopupSMSPendingListView : BaseCore {
        public PopupSMSPendingListView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupSMSPendingList(null);
            InitializeComponent();
        }

        public PopupSMSPendingListView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupSMSPendingList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSMSPendingList(null);
        }
    }
}
