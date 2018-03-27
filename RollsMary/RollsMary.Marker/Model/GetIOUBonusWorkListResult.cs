using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Marker.MarkerService {
    public partial class GetIOUBonusWorkListResult {
        public decimal wRollingWithoutCash {
            get {
                return (wRollS ?? 0) + (wRollI ?? 0) + (wRollCI ?? 0);
            }
        }

        public decimal? wIOUBonusAmt {
            get {
                return ((wPartialPercentage ?? 0) / 100) * ((wDiffAmt ?? 0) / (decimal)10000.0) * (decimal)wRollingWithoutCash;
            }
        }

        public decimal? wIOUBonusAmtImmediate {
            get {
                if (wPartialPercentage == null || wRollS == null || wRollI == null || wRollC == null || wRollCI == null || wRateS == null || wRateI == null || wRateC == null || wRateCI == null)
                    return 0;
                return ((wPartialPercentage) / (decimal)100.0) * (decimal)(((wRollS * (wRateC - wRateS)) + (wRollI * (wRateC - wRateI)) + (wRollCI * (wRateC - wRateCI))) / 10000);
            }
        }

        public decimal? wIOUBonusAmtImmediateUpLv {
            get {
                if (wPartialPercentage == null || wRollS == null || wRollI == null || wRollC == null || wRollCI == null || wRateS == null || wRateI == null || wRateC == null || wRateCI == null)
                    return 0;
                return ((wPartialPercentage) / (decimal)100.0) * (decimal)(((wRollS * (wRateC - wRateS)) + (wRollI * (wRateC - wRateI)) + (wRollCI * (wRateC - wRateCI))) / 10000);
            }
        }
    }
}
