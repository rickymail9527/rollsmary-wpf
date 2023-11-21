using System.Runtime.Serialization;
// 1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
namespace RollsMary.Data.RequestModels.WebApi {
    public class SUN_GetAgentNetPointInHKDRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
