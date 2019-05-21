using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetCustExternalRollDtlRp : BaseListRp {
        [DataMember]
        public List<GetCustExternalRollDtlResult> wLst { get; set; }
    }
}