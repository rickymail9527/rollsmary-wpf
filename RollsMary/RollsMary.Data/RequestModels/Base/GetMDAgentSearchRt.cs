using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMDAgentSearchRt : BaseListRt {
        [DataMember]
        public string pUsrID { get; set; }

        [DataMember]
        public XElement pSearchXML { get; set; }

        [DataMember]
        public string pAgentList { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long? pTeamRID { get; set; }

        [DataMember]
        public char pSizeType { get; set; }

    }
}