using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTranDtlInOutRp : BaseListRp {

        [DataMember]
        public List<GetForeignTranDtlInOutResult> wLst { get; set; }
    }
}