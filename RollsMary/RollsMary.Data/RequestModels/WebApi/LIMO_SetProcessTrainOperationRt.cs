using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_SetProcessTrainOperationRt {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wRefRID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public DateTime wBookingDateTime { get; set; }
        [DataMember]
        public DateTime wOnDateTime { get; set; }
        [DataMember]
        public DateTime? wOffDateTime { get; set; }
        [DataMember]
        public string wCarNum { get; set; }
        [DataMember]
        public string wCustNameLst { get; set; }
        [DataMember]
        public int wCustCount { get; set; }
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
        public List<LIMO_SetProcessTrainOperationLocationModel> wLocationLst { get; set; }
    }

    [DataContract]
    public class LIMO_SetProcessTrainOperationModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wRefRID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public DateTime wBookingDateTime { get; set; }
        [DataMember]
        public DateTime? wOnDateTime { get; set; }
        [DataMember]
        public DateTime? wOffDateTime { get; set; }
        [DataMember]
        public string wCarNum { get; set; }
        [DataMember]
        public string wCustNameLst { get; set; }
        [DataMember]
        public int wCustCount { get; set; }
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
    public class LIMO_SetProcessTrainOperationLocationModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wTrainOperationRID { get; set; }
        [DataMember]
        public long wRefRID { get; set; }
        [DataMember]
        public string wLocation { get; set; }
        [DataMember]
        public int wSeqNo { get; set; }
        [DataMember]
        public DateTime wCreateDateTime { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
    }
}
