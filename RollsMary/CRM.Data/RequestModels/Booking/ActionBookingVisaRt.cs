using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingVisaRt : BaseRt {
               
        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingVisaResult pBookingVisaResult { get; set; }

        [DataMember]
        public List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }

        [DataMember]
        public AdditionalExpensesServiceCounterRt pAdditionalExpenseServiceCounter { get; set; }

        [DataMember]
        public SetVisaCollectionResult pVisaCollectionResult { get; set; }

    }
}
