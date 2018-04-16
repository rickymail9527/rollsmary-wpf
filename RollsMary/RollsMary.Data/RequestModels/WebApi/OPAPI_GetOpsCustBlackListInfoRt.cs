using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_GetOpsCustBlackListInfoRt : BaseRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AgentCode { get; set; }
        [DataMember]
        public string CustName { get; set; }

    
    }
}
