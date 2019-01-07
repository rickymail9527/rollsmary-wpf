using RollsMary.Base.View;


namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class CompanyPublicIPView : BaseCore {
        public CompanyPublicIPView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyPublicIPLst(null);
            InitializeComponent();
        }

        public CompanyPublicIPView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyPublicIPLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompanyPublicIPLst(null);
        }
    }
}
