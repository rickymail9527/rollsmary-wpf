using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class SetIpadCrashLogRt {
        [DataMember]
        public string pException { get; set; }

        [DataMember]
        public DateTime? pCrashTime { get; set; }

        [DataMember]
        public string pUserName { get; set; }

        [DataMember]
        public string pVersion { get; set; }
    }
}