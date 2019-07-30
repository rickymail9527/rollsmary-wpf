using CRM.Data.DataContext.ShareContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAgentFollowLstRp : BaseRp {
        [DataMember]
        public GetAgentFollowLstResult[] wLst { get; set; }
    }
}