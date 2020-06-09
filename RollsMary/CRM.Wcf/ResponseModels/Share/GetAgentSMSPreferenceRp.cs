using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAgentSMSPreferenceRp : BaseRp {
        [DataMember]
        public List<GetAgentSMSPreferenceResult> wLst { get; set; }
    }
}