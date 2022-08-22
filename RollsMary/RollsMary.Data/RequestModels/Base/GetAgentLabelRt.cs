

using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentLabelRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pLang { get; set; }
        [DataMember]
        public string pDept { get; set; }
    }
}
