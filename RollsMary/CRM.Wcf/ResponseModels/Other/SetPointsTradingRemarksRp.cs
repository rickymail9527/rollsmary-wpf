using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class SetPointsTradingRemarksRp : BaseListRp {
        [DataMember]
        public List<SetPointsTradingRemarksResult> wLst { get; set; }
    }
}