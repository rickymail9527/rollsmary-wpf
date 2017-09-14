using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetServiceCounterLogDtRt : BaseListRt {
        [DataMember]
        public string wCompNo { set; get; }
        [DataMember]
        public DateTime pDate { set; get; }
    }
}
