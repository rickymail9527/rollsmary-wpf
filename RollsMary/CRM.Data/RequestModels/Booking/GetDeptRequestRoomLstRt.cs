using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomLstRt : BaseListRt {
        [DataMember]
        public string pXMLFilter { get; set; }
    }
}
