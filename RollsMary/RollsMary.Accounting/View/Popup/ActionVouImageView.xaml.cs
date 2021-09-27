using RollsMary.Base.View;

namespace RollsMary.Accounting.View.Popup {
    /// <summary>
    /// Interaction logic for ActionVouImageView.xaml
    /// </summary>
    public partial class ActionVouImageView : BaseCore {
        public ActionVouImageView() {
            this.DataContext = ViewModel.ViewModelLocator.ActionVouImage(null);
            InitializeComponent();
        }

        public ActionVouImageView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.ActionVouImage(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ActionVouImage(null);
        }
    }
}
