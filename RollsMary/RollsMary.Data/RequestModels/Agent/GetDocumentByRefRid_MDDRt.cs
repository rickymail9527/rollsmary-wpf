using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetDocumentByRefRid_MDDRt : BaseListRt {

        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public XElement pConditionXML { get; set; }
    }
}
