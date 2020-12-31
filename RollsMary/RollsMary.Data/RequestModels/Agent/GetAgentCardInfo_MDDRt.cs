using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentCardInfo_MDDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public XElement pXML { get; set; }

    }
}
