using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionCheckInServiceRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingCheckInServiceResult pBookingCheckInServiceResult { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }
    }
}
