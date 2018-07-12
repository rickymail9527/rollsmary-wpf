using RollsMary.Base.View;


namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for OperatingApprovalView.xaml
    /// </summary>
    public partial class PopupOperateFaceProcessView : BaseCore {
        public PopupOperateFaceProcessView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateFaceProcess(null);
            InitializeComponent();
        }

        public PopupOperateFaceProcessView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateFaceProcess(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateFaceProcess(null);
        }
    }
}
