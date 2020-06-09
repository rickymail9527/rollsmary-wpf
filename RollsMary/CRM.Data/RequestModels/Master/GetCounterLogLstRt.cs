using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetCounterLogLstRt : BaseListRt {
        [DataMember]
        public long pCounterRID { set; get; }

        [DataMember]
        public DateTime pDate { set; get; }
    }
}
