using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetAgentFollowUpRt : BaseListRt {

        [DataMember]
        public List<SetAgentFollowUpResult> pLst { get; set; }


    }
}