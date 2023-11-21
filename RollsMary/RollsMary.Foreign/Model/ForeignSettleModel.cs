using System.ComponentModel;
using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.Foreign.Model {

    public class ForeignSettleModel : ModelBase {

        public string wForeignAgentCode_Display { get; set; }
        public decimal wRatio { get; set; }
        public decimal wSettleCommissionIn { get; set; }
        public decimal wSettleCommission { get; set; }
        public decimal wSettleRealWinLoss { get; set; }

    }
}