using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetHotelRequestRt : BaseRt {
        [DataMember]
        public List<SetHotelRequestResult> pLst { get; set; }

    }
}