using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetBPlayTranDtl_BaseRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtl_BaseResult> wLst { get; set; }
    }
}