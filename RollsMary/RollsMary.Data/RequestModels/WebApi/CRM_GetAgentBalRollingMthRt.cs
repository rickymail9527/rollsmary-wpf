using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRM_GetAgentBalRollingMthRt {
        [DataMember]
        public DateTime? StartDateTime { get; set; }
        [DataMember]
        public DateTime? EndDateTime { get; set; }
    }
}
