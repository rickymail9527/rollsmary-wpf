using RollsMary.Data.DataContext.SMSOperateDbContext;
using RollsMary.Wcf.ResponseModels.SMS;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMSOperateDb {
    [DataContract]
    public class GetReportOperateCompOptLst_REPORTRp: BaseSMSRp {
        [DataMember]
        public List<GetReportOperateCompOptLst_REPORTResult> wLst { get; set; }
    }
}