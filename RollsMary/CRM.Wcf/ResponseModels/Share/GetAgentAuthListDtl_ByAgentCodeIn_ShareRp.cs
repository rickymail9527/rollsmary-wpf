using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetAgentAuthListDtl_ByAgentCodeIn_ShareRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthListDtl_ByAgentCodeInResult> wLst { get; set; }
    }
}