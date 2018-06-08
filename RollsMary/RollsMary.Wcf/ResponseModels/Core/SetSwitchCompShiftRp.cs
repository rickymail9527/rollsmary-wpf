using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;
using System.Xml.Linq;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class SetSwitchCompShiftRp : BaseRp {

        [DataMember]
        public SetSwitchCompShiftResult wData { get; set; }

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