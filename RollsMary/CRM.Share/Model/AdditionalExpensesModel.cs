using System.Collections.Generic;

namespace CRM.Share.Model {

    public class AdditionalExpensesModel {
        public AdditionalExpensesDetails pAdditionalExpensesDetails { get; set; }
        public AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter { get; set; }
        public List<VoucherDetails> pVoucherDetails { get; set; }
        public List<string> pUsedVoucherNoLst { get; set; }
    }
}