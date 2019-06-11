using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignTourDtlByRIDRp : BaseListRp {
        [DataMember]
        public List<GetForeignTourDtlByRIDResult> wLst { get; set; }
    }
}