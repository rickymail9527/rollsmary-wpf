using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingHeliRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

#warning 暫時先用GetBookingHeliByBookingRidResult，要改回GetBookingHeliResult
        [DataMember]
        public GetBookingHeliByBookingRidResult pBookingHeliResult { get; set; }

        [DataMember]
        public List<GetPassengerDetailsResult> pPassengerLst { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pPassengerTravelDocLst { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }
    }
}
