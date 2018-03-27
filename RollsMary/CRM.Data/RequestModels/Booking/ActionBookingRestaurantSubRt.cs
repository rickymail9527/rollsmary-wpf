using CRM.Data.DataContext;
using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.RequestModels.Booking;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingRestaurantSubRt : BaseRt {
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingRestaurantResult pSetBookingRestaurantResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }
    }
}
