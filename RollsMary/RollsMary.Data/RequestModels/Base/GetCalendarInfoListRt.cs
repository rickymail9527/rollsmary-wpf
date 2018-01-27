using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetCalendarInfoListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime pFromDate { get; set; }


        [DataMember]
        public DateTime pToDate { get; set; }

    }
}