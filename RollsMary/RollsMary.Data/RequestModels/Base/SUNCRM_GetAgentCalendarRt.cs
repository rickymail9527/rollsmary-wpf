using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SUNCRM_GetAgentCalendarRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }

        [DataMember]
        public DateTime? pDateTo { get; set; }
    }
}