using System.ComponentModel;
using RollsMary.Share.Global;

using RollsMary.Share.Models;

namespace RollsMary.BPlay.Model {

    public class BPlaySettleModel : ModelBase {

        public string wBPlayAgentCode_Display { get; set; }
        public decimal wRatio { get; set; }
        public decimal wSettleCommissionIn { get; set; }
        public decimal wSettleCommission { get; set; }
        public decimal wSettleRealWinLoss { get; set; }
        public decimal wSettleDrink { get; set; }

    }
}