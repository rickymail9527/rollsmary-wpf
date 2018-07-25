using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingPrivatePlaneRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingPrivatePlaneResult pBookingPrivatePlaneResult { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public List<SetPrivatePlaneRouteDtlResult> pPrivatePlaneRouteLst { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }

    }
}

