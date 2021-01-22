using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowRollingModel : ModelBase {

        public string wAgentCode_Display { get; set; }

        public string wCName { get; set; }

        public string wChipCode { get; set; }

        public string wCurrCode { get; set; }

        public decimal wRolling { get; set; }
    }
}