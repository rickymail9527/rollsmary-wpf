using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionAdditionalExpensesResult : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public SetBookingAdditionalExpensesResult pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }
    }
}
