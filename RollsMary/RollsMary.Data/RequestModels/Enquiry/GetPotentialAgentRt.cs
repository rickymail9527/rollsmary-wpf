using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetPotentialAgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pAccountType { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pShowwDrink { get; set; }
    }
}