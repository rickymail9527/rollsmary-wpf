using System.Runtime.Serialization;
// 3.1   Get Agent In House Summary (戶口動態- ALL)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInHouseSummaryByCageRt {
        [DataMember]
        public string agent_codein { get; set; }
    }

}