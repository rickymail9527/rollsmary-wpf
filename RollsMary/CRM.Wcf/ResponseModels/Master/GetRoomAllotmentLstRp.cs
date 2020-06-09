using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRoomAllotmentLstRp : BaseRp {
        [DataMember]
        public List<GetRoomAllotmentLstResult> wLst { get; set; }
    }
}