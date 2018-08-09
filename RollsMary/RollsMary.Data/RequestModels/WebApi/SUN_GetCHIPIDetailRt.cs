using System.Runtime.Serialization;
// 1.16   Get CHIPI Detail (存單明細)
namespace RollsMary.Data.RequestModels.WebApi {
    public class SUN_GetCHIPIDetailRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }

        [DataMember]
        public string yearmth { get; set; }


    }
}
