using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetAgentSummary_UpLvInfoResult {
        private decimal _wAllIOUOutstanding;
        private decimal _wIOUOutStandAmt;

        [DataMember]
        public decimal wAllIOUOutstanding {
            get {
                return Convert.ToDecimal(wOutStandAmt) + (wSIOUOutstandingAmtYellow ?? 0) + (wSIOUOutstandingAmtForeign ?? 0) + wSIOUOutstandingAmtCash ?? 0;
            }
            set { _wAllIOUOutstanding = value; }
        }

        [DataMember]
        public decimal wIOUOutStandAmt {
            get {
                return Convert.ToDecimal(wOutStandAmt);
            }
            set { _wIOUOutStandAmt = value; }
        }
    }
}