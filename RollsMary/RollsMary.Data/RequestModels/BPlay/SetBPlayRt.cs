using RollsMary.Data.DataContext.BPlayDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class SetBPlayRt : BaseRt {

        [DataMember]
        public List<GetBPlayTranDtlResult> pBPlayTranDtl_Lst { get; set; }

        [DataMember]
        public List<GetBPlayTranAgentResult> pBPlayTranAgent_Lst { get; set; }

        [DataMember]
        public List<GetBPlayTranDtlInOutResult> pBPlayTranDtlInOut_Lst { get; set; }

        [DataMember]
        public BPlayModelExtend pBPlayModelExtend { get; set; }
    }

    public class BPlayModelExtend {
        public long pTelebetTranDtlRowID { get; set; }
        public string pFlowCd { get; set; }
    }

}