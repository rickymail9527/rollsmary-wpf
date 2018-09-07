using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetTableDtl_ByTableCodeInRp : BaseListRp {

        [DataMember]
        public List<GetTableDtl_ByTableCodeInResult> wLst { get; set; }
    }
}