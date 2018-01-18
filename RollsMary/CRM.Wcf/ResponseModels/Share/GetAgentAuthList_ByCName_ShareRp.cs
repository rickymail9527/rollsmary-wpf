using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetAgentAuthList_ByCName_ShareRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByCNameResult> wLst { get; set; }
    }
}