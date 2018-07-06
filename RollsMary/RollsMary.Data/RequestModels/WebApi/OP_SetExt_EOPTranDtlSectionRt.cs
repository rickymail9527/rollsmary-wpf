using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_SetExt_EOPTranDtlSectionRt : BaseRt {
        [DataMember]
        public List<OP_SetExt_EOPTranDtlSectionResult> pLst;
    }
}
