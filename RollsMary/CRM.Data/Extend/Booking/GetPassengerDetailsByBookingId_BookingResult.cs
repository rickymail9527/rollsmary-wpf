using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetPassengerDetailsByBookingId_BookingResult {
        [DataMember]
        public string wTakeOffDtStr { get; set; }
    }
}
