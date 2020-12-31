using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetCapitalTran_FreezeSourceRp : BaseListRp{
        [DataMember]
        public List<GetCapitalTran_FreezeSourceResult> wLst { get; set; }
    }
}