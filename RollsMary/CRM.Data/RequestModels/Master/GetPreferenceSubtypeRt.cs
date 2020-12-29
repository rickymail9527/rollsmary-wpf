using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPreferenceSubtypeRt : BaseListRt {
        [DataMember]
        public Int64 @pwPreferenceTypeId { get; set; }

        [DataMember]
        public string @pwStatus { get; set; }
    }
}
