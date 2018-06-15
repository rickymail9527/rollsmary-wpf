using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GenOperateDailySMSRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pGenSMS { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }
}