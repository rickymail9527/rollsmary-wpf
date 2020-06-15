using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetServiceCounterRp : BaseRp {
        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}