using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAgentFollowUpDtlRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }   
    }
}
