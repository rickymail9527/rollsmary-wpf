using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetPointsTradingRemarksRp : BaseListRp {
        [DataMember]
        public List<GetPointsTradingRemarksResult> wLst { get; set; }
    }
}