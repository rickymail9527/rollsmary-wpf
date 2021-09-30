using RollsMary.Data.DataContext.OperateDbContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {
    
    [DataContract]
    public class OP_GetAgent_ByKeyLstRt : BaseListRt {
        [DataMember]
        public List<GetEnquiryTranLogLstByIsSetLineGrpResult> _Lst { get; set; }
    }
}
