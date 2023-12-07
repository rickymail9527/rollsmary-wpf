using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class ActionRoomAllotRp : BaseRp {
        [DataMember]
        public List<ActionRoomAllotmentResult> wLst { get; set; }

        [DataMember]
        public long? pRoomAllotmentNameRid { get; set; }
    }
}