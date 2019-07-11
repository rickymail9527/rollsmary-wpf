using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentLabelMDRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pFunctionCd { get; set; }
        [DataMember]
        public string pLang { get; set; }
    }
}
