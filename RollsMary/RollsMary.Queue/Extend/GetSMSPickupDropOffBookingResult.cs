using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {

    public partial class GetSMSPickupDropOffBookingResult {
        public string wRegionName { get; set; }      
        public int wNoOfPeople { get; set; }
    }
}