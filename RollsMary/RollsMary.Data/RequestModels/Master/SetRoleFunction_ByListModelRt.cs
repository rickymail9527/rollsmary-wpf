using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetRoleFunction_ByListModelRt : BaseRt {

        [DataMember]
        public List<SetRoleFunctionModel> pRoleFunctionListData { get; set; }
    }
}