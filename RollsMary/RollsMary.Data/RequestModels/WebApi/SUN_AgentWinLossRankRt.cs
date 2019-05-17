using System.Runtime.Serialization;
// 2.4   Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentWinLossRankRt {
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int recordNo { get; set; }
    }

}
