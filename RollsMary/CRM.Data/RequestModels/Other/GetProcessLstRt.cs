using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetProcessLstRt : BaseListRt {
        [DataMember]
        public string pScopeType { get; set; }
        [DataMember]
        public string pProcessType { get; set; }
    }
}
