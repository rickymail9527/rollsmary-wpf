using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {

    public partial class GetSMSPickupDropOffBookingResult {
        public string wTripInfo { get; set; }      
        public int wNoOfPeople { get; set; }
    }
}