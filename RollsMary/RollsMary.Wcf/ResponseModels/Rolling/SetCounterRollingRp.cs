using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetCounterRollingRp : BaseListRp {

        [DataMember]
        public List<SetCounterRollingResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

        [DataMember]
        public long? wRollTranDtlRID { get; set; }

        [DataMember]
        public long? wRollTranRID { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}