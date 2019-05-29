using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetAgentFollowLstRt : BaseRt {
        [DataMember]
        public List<string> pAgentCodeLst { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
