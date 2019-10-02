namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRemarkView.xaml
    /// </summary>
    public partial class PopupRemarkView : BaseCore {
        public PopupRemarkView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupRemark(null);
            InitializeComponent();
        }

        public PopupRemarkView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupRemark(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRemark(null);
        }
    }
}
