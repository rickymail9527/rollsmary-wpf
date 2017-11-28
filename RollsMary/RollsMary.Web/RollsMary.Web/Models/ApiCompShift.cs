using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class - 9.CompShift(eCompShift)
    /// </summary>
    public class ApiCompShift : ApiBaseAgent {
        public DateTime? wDate { get; set; }
        public string wShift { get; set; }
        public DateTime? wStartDateTime { get; set; }
        public DateTime? wEndDateTime { get; set; }
        public short? wComplete { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wLineGrp { get; set; }
    }
}
