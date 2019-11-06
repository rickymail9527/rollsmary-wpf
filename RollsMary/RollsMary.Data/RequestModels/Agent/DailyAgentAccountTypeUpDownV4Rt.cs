using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class DailyAgentAccountTypeUpDownV4Rt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }
        [DataMember]
        public char? pIsUpdate { get; set; }
        [DataMember]
        public char? pIsKeepLog { get; set; }
        [DataMember]
        public char? pIsManual { get; set; }
        [DataMember]
        public string pFilterJson { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
    }
}
