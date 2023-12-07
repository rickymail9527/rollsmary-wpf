using System.Runtime.Serialization;
// 2.2   Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentRollingRankRt {
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int recordNo { get; set; }
        //public int recordNo { get; set; }
    }

}
