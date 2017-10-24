using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class ActionBookingShowTicketRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetShowTicketBookingInfoByBookingIdResult pShowTicketBookingInfoResult { get; set; }

        [DataMember]
        public GetBookingShowTicketResult pBookingShowTicketResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public AdditionalExpensesServiceCounterRt pAdditionalExpenseServiceCounter { get; set; }

        [DataMember]
        public List<GetShowTicketPriceByBookingShowIdResult> pShowTicketPriceLstResult { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<GetBookingShowTicketResult> pBookingShowTicketCollectionResult { get; set; }
        [DataMember]
        public ActionBookingShowTicketRt pResult { get; set; }
    }
}
