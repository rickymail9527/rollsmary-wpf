using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetSpecialIOUTranByCageRt : BaseListRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pCompCurrCode { get; set; }

        [DataMember]
        public string pSite { get; set; }

        [DataMember]
        public string pBetLocation { get; set; }

        [DataMember]
        public string pAllLevelAgentCodeIn { get; set; }

        [DataMember]
        public bool pIsStatusOpenOnly { get; set; }

        [DataMember]
        public bool pIsStatusCompleteOnly { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pOperateRefNo { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        //[DataMember]
        //public bool pIsReturn { get; set; }
    }
}