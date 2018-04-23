using RollsMary.Data.DataContext.CRMDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCRMDBLookupRp : BaseRp {

        [DataMember]
        public List<GetCRMDBLookupResult> wLst { get; set; }
    }
}