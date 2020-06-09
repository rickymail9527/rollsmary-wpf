using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetComplaintForShareRp : BaseRp {
        [DataMember]
        public List<GetComplaintForShareResult> wLst { get; set; }
    }
}