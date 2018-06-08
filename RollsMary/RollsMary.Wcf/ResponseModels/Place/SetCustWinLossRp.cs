using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetCustWinLossRp : BaseRp {
        [DataMember]
        public long wCustWinLossRowID { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}