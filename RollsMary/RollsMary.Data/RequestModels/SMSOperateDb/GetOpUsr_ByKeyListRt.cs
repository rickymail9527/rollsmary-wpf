using RollsMary.Data.DataContext.OperateContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOpUsr_ByKeyListRt: BaseRt {
        [DataMember]
        public List<GetOpUsr_ByKeyListResult> pOpUsrKeyLstData { get; set; }
    }
}
