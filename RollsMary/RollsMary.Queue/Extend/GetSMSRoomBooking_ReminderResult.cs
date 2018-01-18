using System.Runtime.Serialization;
using System;

namespace RollsMary.Queue.DataContext {
    public partial class GetSMSRoomBooking_ReminderResult {
        public string wBookingInfo { get; set; }     
        public string wCheckInDateStr { get; set; }
    }

}