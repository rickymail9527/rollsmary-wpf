using System.Xml.Linq;
using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetQueProcsRp : SetBaseRp {
        [DataMember]
        public List<SetQueProcsResult> wData { get; set; }
        [DataMember]
        public string pProcsType { get; set; }

        [DataMember]
        public XElement pSpParamXML { get; set; }

        [DataMember]
        public long RowId { get; set; }
    }
}