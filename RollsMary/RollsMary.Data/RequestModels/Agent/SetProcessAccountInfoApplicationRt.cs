using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetProcessAccountInfoApplicationRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pAlteredAgentCodeIn { get; set; }
        [DataMember]
        public string pAgentDataJson { get; set; }
        [DataMember]
        public string pAgentExtDataJson { get; set; }
        [DataMember]
        public string pAgentAuthAccessJson { get; set; }
        [DataMember]
        public string pAllAlteredStr { get; set; }
        [DataMember]
        public string pAllAlteredManageStr { get; set; }
        [DataMember]
        public string pAppliedReason { get; set; }
        [DataMember]
        public string pDataChangedFieldJson { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]
        public long pAuthBy { get; set; }
    }
}
