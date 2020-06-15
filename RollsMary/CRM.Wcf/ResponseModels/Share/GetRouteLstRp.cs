using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetRouteLstRp : BaseRp {
        [DataMember]
        public List<GetRouteLst_ShareResult> wLst { get; set; }
    }
}