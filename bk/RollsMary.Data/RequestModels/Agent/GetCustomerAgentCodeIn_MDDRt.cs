using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetCustomerAgentCodeIn_MDDRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public XElement pConditionXML { get; set; }
    }
}
