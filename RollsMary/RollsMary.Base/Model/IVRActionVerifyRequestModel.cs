using RollsMary.Share.Models;

namespace RollsMary.Base.Model {
    public class IVRActionVerifyRequestModel: ModelBase {
        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }
    }
}
