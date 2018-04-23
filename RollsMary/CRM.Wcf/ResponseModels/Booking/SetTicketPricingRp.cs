using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class SetTicketPricingRp : BaseListRp {
        [DataMember]
        public List<SetTicketPricingResult> wLst { get; set; }

        [DataMember]
        public Int64? RowId { get; set; }
    }
}