using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetAdviceRt: BaseListRt {
        [DataMember]
        public List<GetAdviceResult> pLst { get; set; }        

    }
}