using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for PopupOperateCompCreditView.xaml
    /// </summary>
    public partial class OperateCompCreditView : BaseCore {
        public OperateCompCreditView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompCredit(null);
            InitializeComponent();
        }

        public OperateCompCreditView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompCredit(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCompCredit(null);
        }
    }
}
