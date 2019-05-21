using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetPointsTradingRt: BaseListRt {
        [DataMember]
        public List<GetPointsTradingResult> pLst { get; set; }        

    }
}