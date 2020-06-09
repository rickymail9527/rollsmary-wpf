using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class ActionRoomAllotmentRp : BaseRp {
        [DataMember]
        public long? wRoomAllotmentRID { get; set; }

        [DataMember]
        public List<ActionRoomAllotmentResult> wLst { get; set; }
    }
}