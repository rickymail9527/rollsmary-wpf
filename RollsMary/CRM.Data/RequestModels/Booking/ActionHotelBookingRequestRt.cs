using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionHotelBookingRequestRt : BaseRt {
        [DataMember]
        public SetHotelBookingRequestResult pHotelRequestResult { get; set; }

        [DataMember]
        public List<SetHotelBookingRequestDtlResult> pHotelRequestDtlLst { get; set; }

    }
}