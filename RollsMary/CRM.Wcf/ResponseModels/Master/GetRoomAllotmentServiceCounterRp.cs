using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoomAllotmentServiceCounterRp : BaseListRp {

        [DataMember]
        public List<GetRoomAllotmentServiceCounterResult> wLst { get; set; }
    }
}