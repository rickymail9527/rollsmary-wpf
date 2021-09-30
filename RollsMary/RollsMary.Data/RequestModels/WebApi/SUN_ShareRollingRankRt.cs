using System.Runtime.Serialization;
// 2.1   Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]

    public class SUN_ShareRollingRankRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public int recordNo { get; set; }
    }
}
