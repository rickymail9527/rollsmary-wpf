using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetBPlayTranDtl_MarkerRt : BaseListRt {

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pBPlayTranRefNo { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public DateTime? pSettleDate { get; set; }

        [DataMember]
        public string pStatusBPlay { get; set; }

        [DataMember]
        public int pGameSite { get; set; }

        [DataMember]
        public string pRollTranYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}