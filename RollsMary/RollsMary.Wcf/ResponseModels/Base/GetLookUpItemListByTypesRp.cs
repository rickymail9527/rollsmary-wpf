using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetLookUpItemListByTypesRp : BaseListRp {
        [DataMember]
        public Dictionary<string, List<GetLookUpItemListByTypesResult>> wResult { get; set; }
    }
}