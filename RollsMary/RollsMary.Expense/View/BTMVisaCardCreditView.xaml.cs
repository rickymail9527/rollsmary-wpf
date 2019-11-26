using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->設定信用額
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class BTMVisaCardCreditView : BaseCore {
        public BTMVisaCardCreditView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardCredit(null);
            InitializeComponent();
        }

        public BTMVisaCardCreditView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardCredit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BTMVisaCardCredit(null);
        }
    }
}
