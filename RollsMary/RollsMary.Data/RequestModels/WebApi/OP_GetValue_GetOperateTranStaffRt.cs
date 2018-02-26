using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_GetValue_GetOperateTranStaffRt : BaseRt {

        [DataMember]
        public List<OpCodeKeyModel> pKeyLst { get; set; }

        [DataMember]
        public long? pOperateLocationGrp { get; set; }

    }
}