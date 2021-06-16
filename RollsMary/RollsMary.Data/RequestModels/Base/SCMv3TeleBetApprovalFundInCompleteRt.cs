using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SCMv3TeleBetApprovalFundInCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

        [DataMember]
        public List<TelebetTranDtlFundInRefModel> pTelebetTranDtlFundInRefLst { get; set; }

        [DataMember]
        public List<ChipTranMappingModel> pChipTranMapping { get; set; }

        [DataMember]
        public string pIsFundInComplete { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }

    public class TelebetTranDtlFundInRefModel {
        public long RowID { get; set; }
        public long AdmissionID { get; set; }
        public long TelebetTranDtlRID { get; set; }
        public string ActionType { get; set; }
        public string UUID { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public string RecordState { get; set; }
    }

    public class ChipTranMappingModel {
        public long RowID { get; set; }

        public long ChipTranRid { get; set; }

        public string RecType { get; set; }

        public long RefRid { get; set; }

        public string RefNo { get; set; }

        public string RecordState { get; set; }
    }
}
