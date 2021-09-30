using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using GalaSoft.MvvmLight;

namespace RollsMary.CreditControl.Model {
    public class AgentListModel {
        public string wTitle { get; set; }
        public string wStatus { get; set; }
        public decimal wAmountHKD { get; set; }
        public decimal wAlmostDueHKD { get; set; }
        public decimal wCredit { get; set; }
        public decimal wOverdueHKD { get; set; }
        public decimal wPenaltyHKD { get; set; }
    }
}
