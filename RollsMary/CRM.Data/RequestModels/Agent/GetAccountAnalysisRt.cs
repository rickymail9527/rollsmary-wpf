using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetAccountAnalysisRt : BaseListRt {

        [DataMember]
        public string pwAgentCodeIn { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}
