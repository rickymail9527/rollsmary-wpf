using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetSMSMessageLangRp: BaseListRp {
        [DataMember]
        public List<GetSMSMessageLangResult> wLst { get; set; }
    }
}