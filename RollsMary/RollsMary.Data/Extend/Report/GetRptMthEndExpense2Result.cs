using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetRptMthEndExpense2Result {
        public decimal wTtlBFExpense {
            get {
                return (wBalBFExpenseShare ?? 0) + (wBalBFExpenseNonShare ?? 0) + (wBalBFCardExpense ?? 0);
            }
            set { }
        }

        public decimal wTtlPayExpense {
            get {
                return (wBalExpenseShare ?? 0) + (wBalExpenseNonShare ?? 0) + (wBalCardExpense ?? 0) + (wBalBFExpenseShare ?? 0) + (wBalBFExpenseNonShare ?? 0) + (wBalBFCardExpense ?? 0);
            }
            set { }
        }

        public decimal wTtlPointShare {
            get {
                return (wBFPointShare ?? 0) + (wPointShare ?? 0);
            }
            set { }
        }

        public decimal wTtlPointNonShare {
            get {
                return (wBFPointNonShare ?? 0) + (wPointNonShare ?? 0);
            }
            set { }
        }

        public decimal wTtlExpense {
            get {
                return (wExpenseShare ?? 0) + (wCardExpense ?? 0) + (wExpenseNonShare ?? 0);
            }
            set { }
        }

        public decimal wTtlExpenseShare {
            get {
                return (wExpenseShare ?? 0) + (wCardExpense ?? 0) + (wBFCardExpense ?? 0) + (_wBFExpenseShare ?? 0);
            }
            set { }
        }

        public decimal wTtlExpenseNonShare {
            get {
                return (wBFExpenseNonShare ?? 0) + (wExpenseNonShare ?? 0);
            }
            set { }
        }
    }
}