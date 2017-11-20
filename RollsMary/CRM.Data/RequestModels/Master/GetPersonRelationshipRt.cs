using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonRelationshipRt : BaseListRt
    {
        [DataMember]
        public string @pwStatus { get; set; }

        [DataMember]
        public string @pwRelationType { get; set; }

        [DataMember]
        public Int64 @pwPersonId { get; set; }
        
    }

}
