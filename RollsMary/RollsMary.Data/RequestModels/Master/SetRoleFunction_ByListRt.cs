using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetRoleFunction_ByListRt : BaseRt {

        [DataMember]
        public List<GetRoleFunctionList_ByRoleCdResult> pRoleFunctionListData { get; set; }

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public long pRoleRid { get; set; }
    }
}