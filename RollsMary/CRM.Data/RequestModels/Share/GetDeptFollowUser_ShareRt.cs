using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetDeptFollowUser_ShareRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
