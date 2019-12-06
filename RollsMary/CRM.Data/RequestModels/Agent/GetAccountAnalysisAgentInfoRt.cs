using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetAccountAnalysisAgentInfoRt : BaseListRt {

        [DataMember]
        public string pwAgentCodeIn { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}
