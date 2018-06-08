using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetOfflineInfoRt : BaseRt {
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSPName { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pParamJSON { get; set; }

        [DataMember]
        public string pParamUpdate { get; set; }

        [DataMember]
        public char pIsSkipBatchNTran { get; set; }

        [DataMember]
        public XElement pOfflineRIDMappingXML { get; set; }
    }
}
