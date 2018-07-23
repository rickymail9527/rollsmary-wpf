using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetVisaCollectionRt : BaseRt {
        [DataMember]
        public List<SetVisaCollectionResult> pLst { get; set; }
    }
}
