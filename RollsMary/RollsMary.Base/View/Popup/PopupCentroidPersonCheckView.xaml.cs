namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRemarkView.xaml
    /// </summary>
    public partial class PopupCentroidPersonCheckView : BaseCore {
        public PopupCentroidPersonCheckView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCentroidPersonCheck(null);
            InitializeComponent();
        }

        public PopupCentroidPersonCheckView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCentroidPersonCheck(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCentroidPersonCheck(null);
        }
    }
}
