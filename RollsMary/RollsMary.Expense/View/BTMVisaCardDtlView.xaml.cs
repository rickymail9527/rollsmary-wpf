using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->會員卡記錄
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class BTMVisaCardDtlView : BaseCore {
        public BTMVisaCardDtlView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardDtl(null);
            InitializeComponent();
        }

        public BTMVisaCardDtlView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BTMVisaCardDtl(null);
        }
    }
}
