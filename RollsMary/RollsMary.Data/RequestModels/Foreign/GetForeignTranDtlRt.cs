using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignTranDtlRt : BaseListRt {

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public DateTime? pSettleDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public char pIsShowAll { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }

        [DataMember]
        public string pIsTourFinish { get; set; }

        [DataMember]
        public string pGameSite { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}