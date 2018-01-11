using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetHotelRequestByRid_ShareRp : BaseRp {
        [DataMember]
        public List<GetHotelRequestByRid_ShareResult> wLst { get; set; }
    }
}