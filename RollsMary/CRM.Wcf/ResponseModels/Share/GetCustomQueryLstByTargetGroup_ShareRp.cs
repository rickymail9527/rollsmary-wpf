using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetCustomQueryLstByTargetGroup_ShareRp : BaseListRp {
        [DataMember]
        public List<GetCustomQueryLstByTargetGroupResult> wLst { get; set; }
    }
}