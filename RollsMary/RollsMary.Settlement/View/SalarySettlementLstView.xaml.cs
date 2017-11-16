using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SalarySettlementLstView.xaml
    /// </summary>
    public partial class SalarySettlementLstView : BaseCore {
        public SalarySettlementLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SalarySettlementLst(null);
            InitializeComponent();
        }

        public SalarySettlementLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SalarySettlementLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SalarySettlementLst(null);
        }
    }
}
