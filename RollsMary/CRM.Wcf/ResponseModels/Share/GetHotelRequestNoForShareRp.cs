using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetHotelRequestNoForShareRp : BaseRp {
        [DataMember]
        public List<GetHotelRequestNoForShareResult> wLst { get; set; }
    }
}