using CRM.Data.DataContext.BookingDataContext;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingHotelRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingHotelResult pBookingHotelResult { get; set; }
      
    }
}