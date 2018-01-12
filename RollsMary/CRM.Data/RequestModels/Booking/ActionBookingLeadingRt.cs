using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class ActionBookingLeadingRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingLeadingResult pBookingLeadingResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }
    }
}
