using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRollingDailyShareRt : BaseListRt {

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}