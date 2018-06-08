using System;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetPlaceShiftRp : BaseRp {
        [DataMember]
        public DateTime? wShiftDate { get; set; }

        [DataMember]
        public XElement wOfflineParamUpdateXML { get; set; }

        [DataMember]
        public XElement wOfflineRIDMappingXML { get; set; }
    }
}