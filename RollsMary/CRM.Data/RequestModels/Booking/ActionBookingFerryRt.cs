using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingFerryRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingFerryResult pBookingFerryResult { get; set; }

        [DataMember]
        public List<SetAllotmentTicketResult> pAllotmentTicketLst { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

    }
}