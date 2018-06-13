using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Rolling.RollingService {
    partial class GetCounterBalAuditV2Result {
        public Decimal wTranCompCapitalAmt {
            get { return (wTotalChipBAmt ?? 0) + (wTotalChipIAmt ?? 0) - wTotalIOUAmt ?? 0; }
        }
    }
}
