using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetUsrSMSTel_BASERp : BaseListRp {
        [DataMember]
        public List<GetUsrSMSTel_BASEResult> wLst { get; set; }
    }
}