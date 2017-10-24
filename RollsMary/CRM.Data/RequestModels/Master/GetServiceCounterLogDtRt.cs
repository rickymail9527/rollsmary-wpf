using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetServiceCounterLogDtRt : BaseListRt {
        [DataMember]
        public long wCounterRid { set; get; }
        [DataMember]
        public DateTime pDate { set; get; }
    }
}
