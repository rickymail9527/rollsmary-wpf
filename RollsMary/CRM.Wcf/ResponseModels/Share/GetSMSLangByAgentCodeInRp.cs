using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetSMSLangByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetSMSLangByAgentCodeInResult> wLst { get; set; }
    }
}