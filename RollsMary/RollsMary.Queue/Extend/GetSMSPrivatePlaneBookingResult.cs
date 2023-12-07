using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {

    public partial class GetSMSPrivatePlaneBookingResult {
        public string wTripInfoDtl { get; set; }
        public string wFirstTripDepartDateStr { get; set; }
    }
}