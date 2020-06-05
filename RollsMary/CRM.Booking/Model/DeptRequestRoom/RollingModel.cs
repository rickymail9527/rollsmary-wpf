using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    public sealed class RollingModel : MvvmObserver {
        public RollingModel(string agentCodeIn) {
            this.AgentCodeIn = agentCodeIn;
        }

        public string AgentCodeIn { get; }

        private DateTime __date;
        public DateTime Date {
            get { return __date.Date; }
            set { this.SetValue(ref __date, value.Date); }
        }

        private decimal __rollingAmt;
        public decimal RollingAmt {
            get { return __rollingAmt; }
            set { this.SetValue(ref __rollingAmt, value); }
        }

        private decimal __rollingPercent;
        public decimal RollingPercent {
            get { return __rollingPercent; }
            set { this.SetValue(ref __rollingPercent, value); }
        }
    }
}
