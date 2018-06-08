using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class ERollTranRecordInsertXMLRp : BaseListRp {

        //[DataMember]
        //public string wMsg { get; set; }

        [DataMember]
        public long? wRollTranDtlRID { get; set; }

        [DataMember]
        public long? wRollTranRID { get; set; }

        [DataMember]
        public string wAgentMsg { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}