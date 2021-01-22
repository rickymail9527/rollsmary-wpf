using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OpTranLogEnquiryView.xaml
    /// </summary>
    public partial class OpTranLogEnquiryView : BaseCore {
        public OpTranLogEnquiryView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OpTranLogEnquiry(null);
            InitializeComponent();
        }
        public OpTranLogEnquiryView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OpTranLogEnquiry(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OpTranLogEnquiry(null);
        }
    }
}
