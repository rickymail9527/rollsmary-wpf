using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRoomAllotmentServiceCounterRt : BaseListRt {

        [DataMember]
        public long pRoomAllotmentNameRid { get; set; }
    }
}