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

        private decimal __rollingSummary;
        public decimal RollingSummary {
            get { return __rollingSummary; }
            set { this.SetValue(ref __rollingSummary, value); }
        }

        private decimal __rollingPercent;
        public decimal RollingPercent {
            get { return __rollingPercent; }
            set { this.SetValue(ref __rollingPercent, value); }
        }
    }
}
