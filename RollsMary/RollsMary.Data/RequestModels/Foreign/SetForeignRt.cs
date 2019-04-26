using RollsMary.Data.DataContext.ForeignDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignRt : BaseRt {

        [DataMember]
        public List<GetForeignTranDtlResult> pForeignTranDtl_Lst { get; set; }

        [DataMember]
        public List<GetForeignTranAgentResult> pForeignTranAgent_Lst { get; set; }

        [DataMember]
        public List<GetForeignTranDtlInOutResult> pForeignTranDtlInOut_Lst { get; set; }
    }
}