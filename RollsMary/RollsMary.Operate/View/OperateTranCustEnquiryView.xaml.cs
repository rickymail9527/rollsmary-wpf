using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateTranLstView.xaml
    /// </summary>
    public partial class OperateTranCustEnquiryView : BaseCore {
        public OperateTranCustEnquiryView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranCustEnquiry(null);
            InitializeComponent();
        }

        public OperateTranCustEnquiryView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranCustEnquiry(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateTranCustEnquiry(null);
        }
    }
}
