using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetPointsTradingLstRp : BaseListRp {
        [DataMember]
        public List<GetPointsTradingLstResult> wLst { get; set; }
    }
}