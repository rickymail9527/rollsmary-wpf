using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionPassengerDetailsRt : BaseRt {
        [DataMember]
        public string pBookingType { get; set; }

        [DataMember]
        public GetPassengerDetailsResult pPassengerResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public List<GetAirTicketRouteLstResult> pAirTicketRouteLst { get; set; }
    }
}
