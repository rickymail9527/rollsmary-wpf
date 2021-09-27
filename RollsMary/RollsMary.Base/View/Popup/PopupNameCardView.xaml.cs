namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupNameCardView.xaml
    /// </summary>
    public partial class PopupNameCardView : BaseCore {
        public PopupNameCardView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupNameCard(null);
            InitializeComponent();
        }

        public PopupNameCardView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupNameCard(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupNameCard(null);
        }
    }
}
