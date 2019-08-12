using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class GetTranLogTableRp :BaseRp{
        [DataMember]
        public List<GetTranLogTableResult> wLst { get; set; }
    }
}