using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class LIMO_SetProcessLimoOrderRt {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wOrderID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public DateTime wServiceTime { get; set; }
        [DataMember]
        public DateTime? wStartDate { get; set; }
        [DataMember]
        public DateTime? wEndDate { get; set; }
        [DataMember]
        public string wPlateNo { get; set; }
        [DataMember]
        public string wDomainCd { get; set; }
        [DataMember]
        public string wPassengerLst { get; set; }
        [DataMember]
        public int wNumPassengers { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
        [DataMember]
        public string wRecordState { get; set; }

        [DataMember]
        public int? wMainCompNo { get; set; }
        [DataMember]
        public List<LIMO_SetProcessLimoOrderDtlModel> wLimoOrderDtlLst { get; set; }
    }

    [DataContract]
    public class LIMO_SetProcessLimoOrderModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wOrderID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public DateTime wServiceTime { get; set; }
        [DataMember]
        public DateTime? wStartDate { get; set; }
        [DataMember]
        public DateTime? wEndDate { get; set; }
        [DataMember]
        public string wPlateNo { get; set; }
        [DataMember]
        public string wDomainCd { get; set; }
        [DataMember]
        public string wPassengerLst { get; set; }
        [DataMember]
        public int wNumPassengers { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
        [DataMember]
        public string wRecordState { get; set; }

        [DataMember]
        public int? wMainCompNo { get; set; }
    }

    [DataContract]
    public class LIMO_SetProcessLimoOrderDtlModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wLimoOrderRid { get; set; }
        [DataMember]
        public long wOrderID { get; set; }
        [DataMember]
        public string wCheckpointTitle { get; set; }
        [DataMember]
        public int wArrivedSeqNo { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
    }
}
