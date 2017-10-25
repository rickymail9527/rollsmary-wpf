using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingHeliRt : BaseRt {
      
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingHeliResult pBookingHeliResult { get; set; }

        [DataMember]
        public System.Collections.Generic.List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }

        [DataMember]
        public AdditionalExpensesServiceCounterRt pAdditionalExpenseServiceCounter { get; set; }


    }
}
