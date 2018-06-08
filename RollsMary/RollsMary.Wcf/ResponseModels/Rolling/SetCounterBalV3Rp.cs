using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetCounterBalV3Rp : BaseListRp {

        [DataMember]
        public List<SetCounterBalV3Result> wLst { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}