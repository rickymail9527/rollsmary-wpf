using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingAdditionalExpensesRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetAdditionalExpenseResult pAdditionalExpenseResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherLst { get; set; }

    }
}