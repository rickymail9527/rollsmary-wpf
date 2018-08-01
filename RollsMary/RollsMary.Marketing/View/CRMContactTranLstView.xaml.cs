using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for CRMContactTranLstView.xaml
    /// </summary>
    public partial class CRMContactTranLstView : BaseCore {
        public CRMContactTranLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.CRMContactTranLstView(null);
            InitializeComponent();
        }

        public CRMContactTranLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.CRMContactTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.CRMContactTranLstView(null);
        }
    }
}
