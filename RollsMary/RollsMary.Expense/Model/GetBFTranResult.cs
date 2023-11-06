namespace RollsMary.Expense.ExpenseService {
    partial class GetBFTranResult {

        private decimal _wInCardAmt;
        public decimal wInCardAmt {
            get {
                _wInCardAmt = wExpGroup != "UO" ? 0 : wInAmt ?? 0;
                return _wInCardAmt;
            }
        }

        private decimal _wInBFAmt;
        public decimal wInBFAmt {
            get {
                _wInBFAmt = wExpGroup == "UO" ? 0 : wInAmt ?? 0;
                return _wInBFAmt;
            }

        }

    }
}
