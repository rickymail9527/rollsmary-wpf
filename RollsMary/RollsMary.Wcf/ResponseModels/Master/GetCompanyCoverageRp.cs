using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetCompanyCoverageRp : BaseListRp {

        [DataMember]
        public List<GetCompanyCoverageResult> wLst { get; set; }
    }
}