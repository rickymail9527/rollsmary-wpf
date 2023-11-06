using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAdviceByAgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public XElement pConditionXML { get; set; }
    }
}
