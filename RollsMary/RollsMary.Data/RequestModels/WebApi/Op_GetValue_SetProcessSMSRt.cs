using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetValue_SetProcessSMSRt : BaseRt {
        [DataMember]
        public System.Xml.Linq.XElement pSmsXML { get; set; }

        [DataMember]
        public System.Xml.Linq.XElement pSmsTelDtlXML { get; set; }

        [DataMember]
        public System.Xml.Linq.XElement pXML { get; set; }
    }
}
