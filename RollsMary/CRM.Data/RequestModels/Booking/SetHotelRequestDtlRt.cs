using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetHotelRequestDtlRt : BaseRt {
        [DataMember]
        public List<SetHotelRequestDtlResult> pLst { get; set; }
    }
}