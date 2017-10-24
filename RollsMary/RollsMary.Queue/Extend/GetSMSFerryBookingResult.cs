using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {

    public partial class GetSMSFerryBookingResult {
        public string wRouteAndClass { get; set; }
        public string wDepartDtStr { get; set; }
    }
}