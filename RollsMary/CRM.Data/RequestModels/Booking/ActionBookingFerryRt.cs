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
        public List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }

        [DataMember]
        public List<SetAllotmentTicketResult> pAllotmentTicketResult { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pEVoucherResult { get; set; }

    }
}