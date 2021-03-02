using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {

    public partial class GetSMSFerryBookingResult {
        public string wRoute { get; set; }
        public string wClass { get; set; }
        public string wDepartDtStr { get; set; }
    }
}