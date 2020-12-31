using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetRoleRt : BaseRt {

        [DataMember]
        public List<GetRole_ByRowIDResult> pRoleData { get; set; }
    }
}