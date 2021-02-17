using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTranDtlRp : BaseListRp {

        [DataMember]
        public List<GetForeignTranDtlResult> wLst { get; set; }
    }
}