using CRM.Data.DataContext.BookingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionHotelChangeCheckInRp : BaseRp {
        [DataMember]
        public ActionHotelChangeCheckInResult ActionHotelChangeCheckInResult { get; set; }

        [DataMember]
        public long? RoomBookingRid { get; set; }

        [DataMember]
        public long? HotelChangeRid { get; set; }
    }
}