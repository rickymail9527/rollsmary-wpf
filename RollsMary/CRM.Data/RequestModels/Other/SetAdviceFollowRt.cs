using CRM.Data.DataContext.OtherDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetAdviceFollowRt : BaseRt {
        [DataMember]
        public List<GetAdviceFollowResult> pLst { get; set; }
    }
}
