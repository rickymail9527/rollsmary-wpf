using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetServiceCounterLogLstRt : BaseListRt {
        [DataMember]
        public string pCounterName { set; get; }
        [DataMember]
        public DateTime pDate { set; get; }

    }
}
