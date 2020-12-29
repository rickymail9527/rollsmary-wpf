using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt : BaseRt {
        [DataMember]
        public long pAppRID { get; set; }
    }
}
