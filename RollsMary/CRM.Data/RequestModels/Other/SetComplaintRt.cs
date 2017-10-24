using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetComplaintRt: BaseListRt {
        [DataMember]
        public List<GetComplaintResult> pLst { get; set; }        

    }
}