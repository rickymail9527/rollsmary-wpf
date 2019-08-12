
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetIOUOutstandingByAgentResult {
        private int? _wDaysPassed;

        [DataMember]
        public int? wDaysPassed {
            get {
                return DateTime.UtcNow.AddHours(8).Date.Subtract((wCheckOutDateTime ?? wCurDateTime).Value.Date).Days + 1;  // expired
            }
            set { _wDaysPassed = value; }
        }

        private decimal _wOutstanding;

        [DataMember]
        public decimal wOutstanding {
            get {
                return Convert.ToDecimal((wAmount ?? 0) - (wTotSetAmt ?? 0));
            }
            set { _wOutstanding = value; }
        }

        private string _wRemark;

        [DataMember]
        public string wRemark {
            get {
                return _wRemark;
            }
            set { _wRemark = value; }
        }

    }
}
