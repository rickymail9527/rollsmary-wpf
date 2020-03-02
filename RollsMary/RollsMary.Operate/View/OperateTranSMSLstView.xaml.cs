using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateTranSMSLstView.xaml
    /// </summary>
    public partial class OperateTranSMSLstView : BaseCore {
        public OperateTranSMSLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranSMSLst(null);
            InitializeComponent();
        }

        public OperateTranSMSLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranSMSLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateTranSMSLst(null);
        }
    }
}
