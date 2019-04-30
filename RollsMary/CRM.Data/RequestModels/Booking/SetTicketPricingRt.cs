using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTicketPricingRt : BaseRt {
        [DataMember]
        public List<SetTicketPricingResult> pLst { get; set; }

    }
}