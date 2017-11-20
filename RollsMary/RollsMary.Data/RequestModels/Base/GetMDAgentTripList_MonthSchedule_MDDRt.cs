using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMDAgentTripList_MonthSchedule_MDDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pTripType { get; set; }

        [DataMember]
        public DateTime pFromDate { get; set; }

        [DataMember]
        public DateTime pToDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}