using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetCalendarInfoByDateRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

    }
}