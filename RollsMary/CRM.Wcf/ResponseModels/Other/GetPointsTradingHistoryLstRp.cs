using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetPointsTradingHistoryLstRp : BaseListRp {
        [DataMember]
        public List<GetPointsTradingHistoryLstResult> wLst { get; set; }
    }
}