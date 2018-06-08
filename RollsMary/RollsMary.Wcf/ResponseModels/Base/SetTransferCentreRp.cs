using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetTransferCentreRp : BaseListRp {

        [DataMember]
        public List<SetTransferCentreResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}