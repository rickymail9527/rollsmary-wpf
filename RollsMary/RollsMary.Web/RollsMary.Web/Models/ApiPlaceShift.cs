using System;

namespace RollsMary.Web.Models {
    public class ApiPlaceShift : ApiBase {
        public string wCageCodeIn { get; set; }
        public DateTime? wDate { get; set; }
        public DateTime? wEndDateTime { get; set; }
        public short wComplete { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
    }
}
