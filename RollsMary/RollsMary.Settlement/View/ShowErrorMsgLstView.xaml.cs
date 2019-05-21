using RollsMary.Base.View;


namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for ShowErrorMsgLstView.xaml
    /// </summary>
    public partial class ShowErrorMsgLstView : BaseCore {
        public ShowErrorMsgLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.ShowErrorMsgLst(null);
            InitializeComponent();
        }

        public ShowErrorMsgLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.ShowErrorMsgLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShowErrorMsgLst(null);
        }
    }
}
