using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignTourDtlByTourRIDRp: BaseListRp {
        [DataMember]
        public List<GetForeignTourDtlByTourRIDResult> wLst { get; set; }
    }
}