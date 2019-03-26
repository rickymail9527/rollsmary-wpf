using System;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentSummary_AllIOUTrace_MDDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDnAgentCodeIn { get; set; }

        [DataMember]
        public string pShow2ndShareIOU { get; set; }

        [DataMember]
        public DateTime? pStartDateTime { get; set; }

        [DataMember]
        public string pIncludeTraceType { get; set; }
        [DataMember]
        public XElement pConditionXML { get; set; }
    }
}
