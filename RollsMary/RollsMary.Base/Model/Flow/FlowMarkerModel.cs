using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowMarkerModel : ModelBase {

        public string wRefNo { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

    }
}