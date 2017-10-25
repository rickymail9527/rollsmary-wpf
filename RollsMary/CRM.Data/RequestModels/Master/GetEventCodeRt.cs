using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetEventCodeRt : BaseListRt {
        [DataMember]
        public string pwLangcd { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pEventCode { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public DateTime? pStartDt { get; set; }
    }
}
