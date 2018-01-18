using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_SetOperateLocationGrpRt : BaseRt {

        [DataMember]
        public List<OP_GetValue_GetOperateLocationGrpLstResult> pLst;

    }
}