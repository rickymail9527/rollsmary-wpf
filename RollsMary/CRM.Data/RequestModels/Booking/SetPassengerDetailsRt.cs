using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetPassengerDetailsRt : BaseRt {
        [DataMember]
        public List<GetPassengerDetailsResult> pLst { get; set; }
    }
}
