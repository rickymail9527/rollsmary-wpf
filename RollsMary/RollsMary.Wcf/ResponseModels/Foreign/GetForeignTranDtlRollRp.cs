using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTranDtlRollRp : BaseListRp {

        [DataMember]
        public List<GetForeignTranDtlRollResult> wLst { get; set; }
    }
}