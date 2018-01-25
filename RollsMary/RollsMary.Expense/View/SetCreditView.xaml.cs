using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->設定信用額
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class SetCreditView : BaseCore {
        public SetCreditView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.SetCredit(null);
            InitializeComponent();
        }

        public SetCreditView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.SetCredit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SetCredit(null);
        }
    }
}
