using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetPassengerDetailsByBookingId_ShareRp : BaseListRp {
        [DataMember]
        public List<GetPassengerDetailsByBookingId_ShareResult> wLst { get; set; }
    }
}