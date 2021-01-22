using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignTourLstRt : BaseListRt {

        [DataMember]
        public string pGameSite { get; set; }

        [DataMember]
        public string pTourType { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }

        [DataMember]
        public DateTime? pBeginForeignStartDate { get; set; }

        [DataMember]
        public DateTime? pEndForeignStartDate { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}