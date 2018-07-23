using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetCRMBookingSummaryForAgentRt : BaseListRt {
        [DataMember]
        public string pFilterXML { get; set; }
    }
}
