using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using GalaSoft.MvvmLight;
using System.ComponentModel;
using RollsMary.Share.Models;

namespace RollsMary.CreditControl.Model {
    public class AgentCreditControlModel :ModelBase {
        
        public char wStatus { get; set; }

        [DefaultValue('N')]
        public char pIncludeSubsidiary { get; set; }

        [DefaultValue('N')]
        public char pOverdueOnly { get; set; }

        [DefaultValue('N')]
        public char pPenaltyOnly { get; set; }

        [DefaultValue('N')]
        public char pBadDebtOnly { get; set; }

        [DefaultValue('N')]
        public char pIsFreezed { get; set; }
    }
}
