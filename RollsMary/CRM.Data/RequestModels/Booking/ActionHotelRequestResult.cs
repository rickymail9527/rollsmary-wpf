using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionHotelRequestResult : BaseRt {

        [DataMember]
        public SetHotelBookingRequestResult pSetHotelBookingRequestResult { get; set; }

        [DataMember]
        public List<SetHotelBookingRequestDtlResult> pSetHotelBookingRequestDtlResult { get; set; }

    }
}