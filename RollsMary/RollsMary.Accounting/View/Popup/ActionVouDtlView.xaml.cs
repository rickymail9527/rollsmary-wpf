using RollsMary.Base.View;

namespace RollsMary.Accounting.View.Popup {
    /// <summary>
    /// Interaction logic for ActionVouDtlView.xaml
    /// </summary>
    public partial class ActionVouDtlView : BaseCore {

        public ActionVouDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ActionVouDtl(null);
            InitializeComponent();
        }

        public ActionVouDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.ActionVouDtl(key);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ActionVouDtl(null);
        }
    }
}
