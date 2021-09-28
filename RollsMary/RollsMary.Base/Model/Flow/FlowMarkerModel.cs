using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowMarkerModel : ModelBase {

        public string wRefNo { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public decimal wRatio { get; set; } //只是好E投錢包會用到

        public string wMTBBatchGuid { get; set; } //只是好E投錢包會用到

    }
}