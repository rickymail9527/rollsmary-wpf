using CRM.Data.DataContext.ShareContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetBooking_ShareRp : BaseListRp {
        [DataMember]
        public List<GetBooking_ShareResult> wLst { get; set; }
    }

}