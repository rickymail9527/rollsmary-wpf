using RollsMary.Data.DataContext.OperateContext;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetValue_GetOpUsr_ByKeyListRt : BaseRt {
        [DataMember]
        public List<OP_GetValue_GetOpUsr_ByKeyListResult> pOpUsrKeyList { get; set; }
    }
}
