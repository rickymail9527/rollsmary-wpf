using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetEnquiryTranLogRp : BaseListRp {
        [DataMember]
        public List<GetEnquiryTranLogResult> wLst { get; set; }
    }
}