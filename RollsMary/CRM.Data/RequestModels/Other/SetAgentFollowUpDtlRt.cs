using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetAgentFollowUpDtlRt : BaseListRt {

        [DataMember]
        public List<SetAgentFollowUpDtlResult> pLst { get; set; }


    }
}