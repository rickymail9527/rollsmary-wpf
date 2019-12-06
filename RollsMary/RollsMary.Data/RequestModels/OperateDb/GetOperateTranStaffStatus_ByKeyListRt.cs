using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetOperateTranStaffStatus_ByKeyListRt : BaseRt {

        [DataMember]
        public List<GetOperateTranStaffStatus_ByKeyListResult> pGetOperateTranStaffLst { get; set; }
       


    }
}