using System.Runtime.Serialization;
//1.2   Get Agent Rolling Detail (戶口概況- 轉碼明細) 
//1.3   Get Agent Win Loss Detail(戶口概況-上下數明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]

    public class UO_AgentSummaryDetailRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public char show_sub { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }

}
