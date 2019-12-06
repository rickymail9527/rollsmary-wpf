using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetUserRoomRp : BaseListRp {
        [DataMember]
        public List<string> wLst { get; set; }
    }
}