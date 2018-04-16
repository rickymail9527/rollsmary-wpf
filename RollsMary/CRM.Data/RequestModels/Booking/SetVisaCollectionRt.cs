using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
  public  class SetVisaCollectionRt : BaseListRt {
        [DataMember]
        public List<SetVisaCollectionResult> pLst { get; set; }
    }
}
