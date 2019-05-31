using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.ReportAccountContext {
    public partial class GetRptVouDtlResult {
        [DataMember]
        public Decimal wDebitAmt {
            get {
                return (wBalType == 'D') ? (wVouAmt == null ? 0 : (Decimal)wVouAmt) : 0;
            }
            private set { }
        }
        [DataMember]
        public Decimal wCreditAmt {
            get {
                return (wBalType == 'C') ? (wVouAmt == null ? 0 : (Decimal)wVouAmt) : 0;
            }
            private set { }
        }
    }
}
