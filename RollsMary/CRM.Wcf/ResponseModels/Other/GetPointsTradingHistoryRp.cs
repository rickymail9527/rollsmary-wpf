using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetPointsTradingHistoryRp : BaseListRp {
        [DataMember]
        public List<GetPointsTradingHistoryResult> wLst { get; set; }
    }
}