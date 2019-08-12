using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetMonthlyInterestWorkListRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAction { get; set; }
    }
}