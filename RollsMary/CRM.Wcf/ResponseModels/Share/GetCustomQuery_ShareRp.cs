using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetCustomQuery_ShareRp : BaseListRp {
        [DataMember]
        public List<GetCustomQueryResult> wLst { get; set; }
    }
}