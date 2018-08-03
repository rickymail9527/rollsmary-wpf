using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class ActionBookingTourRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingTourGuideResult pBookingTourResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }
    }
}
