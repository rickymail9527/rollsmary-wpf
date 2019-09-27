using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class SetProcessOperatingApprovalRp : BaseRp {
        [DataMember]
        public List<SetProcessOperatingApprovalResult> wLst { get; set; }
    }
}