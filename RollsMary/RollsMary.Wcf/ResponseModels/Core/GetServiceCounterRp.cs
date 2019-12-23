using RollsMary.Data.DataContext.CRMDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetServiceCounterRp : BaseRp {

        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}