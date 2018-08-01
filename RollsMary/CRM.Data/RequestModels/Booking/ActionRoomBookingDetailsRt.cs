using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionRoomBookingDetailsRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingRoomResult pRoomBookingResult { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> pHotelDailyCheckInLst { get; set; }
    }
}