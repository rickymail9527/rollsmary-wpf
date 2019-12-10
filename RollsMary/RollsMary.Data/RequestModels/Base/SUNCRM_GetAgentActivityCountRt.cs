using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SUNCRM_GetAgentActivityCountRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public string pActivityType { get; set; }

        [DataMember]
        public int pInterval { get; set; }

        [DataMember]
        public long pUserID { get; set; }
    }
}