namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSearchUsrView.xaml
    /// </summary>
    public partial class PopupSearchUsrView : Base.View.BaseCore {
        public PopupSearchUsrView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupSearchUsr(null);
            InitializeComponent();
        }

        public PopupSearchUsrView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupSearchUsr(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSearchUsr(null);
        }
    }
}