using RollsMary.Data.DataContext.ForeignDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignV2Rt : BaseRt {

        [DataMember]
        public List<GetForeignTranDtl_ByRowIDResult> pForeignTranDtl_Lst { get; set; }

        [DataMember]
        public List<GetForeignTranAgentResult> pForeignTranAgent_Lst { get; set; }

        [DataMember]
        public List<GetForeignTranDtlRollResult> pForeignTranDtlRoll_Lst { get; set; }

        [DataMember]
        public List<GetForeignTranDtlInOutResult> pForeignTranDtlInOut_Lst { get; set; }
    }
}