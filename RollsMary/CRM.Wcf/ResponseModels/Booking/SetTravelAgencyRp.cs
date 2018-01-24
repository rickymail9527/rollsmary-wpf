using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetTravelAgencyRp : BaseListRp {

        [DataMember]
        public List<SetTravelAgencyResult> wLst { get; set; }
    }
}