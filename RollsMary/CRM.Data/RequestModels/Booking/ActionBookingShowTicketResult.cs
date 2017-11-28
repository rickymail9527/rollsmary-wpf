using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingShowTicketResult : BaseRt
    {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetShowTicketBookingInfoByBookingIdResult pShowTicketBookingInfoResult { get; set; }

        [DataMember]
        public SetShowTicketBookingResult pShowTicketBookingResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public AdditionalExpensesServiceCounter pAdditionalExpenseServiceCounter { get; set; }

        [DataMember]
        public List<GetShowTicketPriceByBookingShowIdResult> pShowTicketPriceLstResult { get; set; }

        [DataMember]
        public SetTicketCollectionResult pTicketCollectionResult { get; set; }

        [DataMember]
        public List<SetBookingShowTicketResult> pBookingShowTicketCollectionResult { get; set; }
    }
}
