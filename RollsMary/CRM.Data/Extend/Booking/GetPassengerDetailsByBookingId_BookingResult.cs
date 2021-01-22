using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetPassengerByBookingRidResult {
        [DataMember]
        public string wTakeOffDtStr { get; set; }
    }
}
