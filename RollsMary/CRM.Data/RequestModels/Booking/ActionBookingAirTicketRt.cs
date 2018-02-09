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
        public List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }
        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }
        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }
        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }
        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpensesResult { get; set; }
        [DataMember]
        public AdditionalExpensesServiceCounterRt pAdditionalExpenseServiceCounterResult { get; set; }
        [DataMember]
        public List<GetAirTicketRouteLstResult> pAirTicketRoutessResult { get; set; }
    }
}