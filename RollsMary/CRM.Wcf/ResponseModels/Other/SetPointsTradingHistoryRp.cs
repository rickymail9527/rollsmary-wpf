using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class SetPointsTradingHistoryRp : BaseListRp {
        [DataMember]
        public List<SetPointsTradingHistoryResult> wLst { get; set; }
    }
}