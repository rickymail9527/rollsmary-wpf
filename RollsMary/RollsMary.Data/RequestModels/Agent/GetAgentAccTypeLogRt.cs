using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetAgentAccTypeLogRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pTop { get; set; }

        [DataMember]
        public char? pHasUpdate { get; set; }

        [DataMember]
        public string pUpdDataAction { get; set; }

        [DataMember]
        public System.DateTime pFromDT { get; set; }

        [DataMember]
        public System.DateTime pToDT { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }

}
