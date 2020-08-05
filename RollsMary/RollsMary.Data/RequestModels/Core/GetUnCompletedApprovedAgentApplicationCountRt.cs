using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetUnCompletedApprovedAgentApplicationCountRt : BaseRt {
        [DataMember]
        public string pDeptCode { get; set; }
    }
}
