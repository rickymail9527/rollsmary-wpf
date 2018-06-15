using RollsMary.Base.View;


namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateCompCreditDtlView.xaml
    /// </summary>
    public partial class OperateCompCreditDtlView : BaseCore {
        public OperateCompCreditDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompCreditDtl(null);
            InitializeComponent();
        }

        public OperateCompCreditDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompCreditDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCompCreditDtl(null);
        }
    }
}
