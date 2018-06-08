using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract]
    public class SetBaseRp : BaseRp {

        [DataMember]
        public long ReturnRowID { get; set; }

        [DataMember]
        public List<long> ReturnRowIDList { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}