using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingAirTicketRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingAirTicketResult pBookingAirTicketResult { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }

        [DataMember]
        public List<GetAirTicketRouteLstResult> pAirTicketRouteLst { get; set; }
    }
}