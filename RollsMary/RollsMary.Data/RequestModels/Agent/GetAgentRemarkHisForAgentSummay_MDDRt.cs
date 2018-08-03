using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetAgentRemarkHisForAgentSummay_MDDRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pUserRid { get; set; }

        [DataMember]
        public XElement pConditionXML { get; set; }


    }
}
