using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetPointsTradingRemarksLstRp : BaseListRp {
        [DataMember]
        public List<GetPointsTradingRemarksLstResult> wLst { get; set; }
    }
}