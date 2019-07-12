using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonPreferenceRt : BaseListRt
    {
        [DataMember]
        public string @pwStatus { get; set; }

        [DataMember]
        public string @pwPerferenceSubType { get; set; }

        [DataMember]
        public string @pwPerferenceType { get; set; }

        [DataMember]
        public Int64 @pwPersonId { get; set; }
    }

}
