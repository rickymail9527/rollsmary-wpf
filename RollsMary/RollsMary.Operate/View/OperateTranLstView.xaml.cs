using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateTranLstView.xaml
    /// </summary>
    public partial class OperateTranLstView : BaseCore {
        public OperateTranLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranLst(null);
            InitializeComponent();
        }

        public OperateTranLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateTranLst(null);
        }
    }
}
