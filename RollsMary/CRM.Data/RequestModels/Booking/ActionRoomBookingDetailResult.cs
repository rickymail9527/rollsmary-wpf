using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionRoomBookingDetailResult : BaseRt {

        [DataMember]
        public SetRoomBookingDetailsResult pSetRoomBookingDetailsResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }

        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> pSetHotelCheckInResult { get; set; }

    }
}