using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetEventLstRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }
        [DataMember]
        public string pCode { get; set; }
        [DataMember]
        public DateTime? pStartDate { get; set; }
        [DataMember]
        public DateTime? pEndDate { get; set; }
        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }

    }
}
