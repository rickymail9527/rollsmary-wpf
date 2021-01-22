using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetServiceCounterContactRt : BaseListRt
    {
        [DataMember]
        public long wSeriverCounterRid { get; set; }
        
    }

}
