using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetServiceCounter_ShareRp : BaseListRp {
        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}