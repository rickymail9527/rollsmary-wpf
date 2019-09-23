
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetProcessRollingCentreFundProcessingRp : BaseListRp {

        [DataMember]
        public List<SetRollingCentreExchangeV2Result> wLst { get; set; }

        [DataMember]
        public XElement wTransferCentreXML { get; set; }

        [DataMember]
        public string wGUID { get; set; }

    }
}