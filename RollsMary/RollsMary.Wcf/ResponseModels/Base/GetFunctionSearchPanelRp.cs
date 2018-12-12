using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetFunctionSearchPanelRp : BaseListRp {
        [DataMember]
        public List<GetFunctionSearchPanelResult> wLst { get; set; }
    }
}