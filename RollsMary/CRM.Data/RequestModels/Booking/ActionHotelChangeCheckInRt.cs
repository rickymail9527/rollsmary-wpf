using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionHotelChangeCheckInRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public List<GetHotelChangeDateCheckInByBookingRoomIdResult> pRequest { get; set; }

        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> pSetHotelCheckInResult { get; set; }

        [DataMember]
        public bool pIsUpdateChangeCheckIn { get; set; }

        [DataMember]
        public List<GetHotelChangeResult> pHotelChangeLst { get; set; }
    }
}