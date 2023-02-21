using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetPointsTradingRemarksRt: BaseListRt {
        [DataMember]
        public List<GetPointsTradingRemarksResult> pLst { get; set; }        

    }
}