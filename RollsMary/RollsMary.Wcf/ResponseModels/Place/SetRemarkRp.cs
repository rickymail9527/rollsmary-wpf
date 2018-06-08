using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetRemarkRp : BaseRp {
        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}