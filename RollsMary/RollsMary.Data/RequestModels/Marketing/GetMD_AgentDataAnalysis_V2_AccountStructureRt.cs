using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMD_AgentDataAnalysis_V2_AccountStructureRt : BaseRt {
        [DataMember]
        public long pUsrRid { get; set; }
        [DataMember]
        public string pYearMonth { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pRole { get; set; }
        [DataMember]
        public long pTeamRID { get; set; }
        [DataMember]
        public char pIsReturnTable { get; set; }
        [DataMember]
        public XElement pRtnTableXML { get; set; }
    }
}
