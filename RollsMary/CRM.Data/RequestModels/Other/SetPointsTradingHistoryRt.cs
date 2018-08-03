using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetPointsTradingHistoryRt: BaseListRt {
        [DataMember]
        public List<GetPointsTradingHistoryResult> pLst { get; set; }        

    }
}