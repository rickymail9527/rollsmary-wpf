using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetCustWinLossTranList_MDDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public System.DateTime? pStartDate { get; set; }

        [DataMember]
        public System.DateTime? pEndDate { get; set; }

        [DataMember]
        public string pPlayType { get; set; }

        [DataMember]
        public string pChipType { get; set; }

        [DataMember]
        public XElement pConditionXML { get; set; }
    }
}
