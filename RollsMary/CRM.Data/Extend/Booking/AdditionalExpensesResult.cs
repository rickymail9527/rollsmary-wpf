using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class AdditionalExpensesResult : BaseRt {

        [DataMember]
        public DateTime? wDebitDate { get; set; }

        [DataMember]
        public string wDebitServiceCounter { get; set; }

        [DataMember]
        public string wDebitAccount { get; set; }

        [DataMember]
        public string wDebitClient { get; set; }

        [DataMember]
        public SetAdditionalExpensesResult SetAdditionalExpenses { get; set; }

        [DataMember]
        public string wAccountRequested { get; set; }

        [DataMember]
        public SetBookingResult wSetBookingResult { get; set; }

        [DataMember]
        public List<SeteVoucherResult> wSeteVoucherList { get; set; }
    }
}
