using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRollingDailyDynamicRt : BaseListRt {

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pExcludeAgentUpLv { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}