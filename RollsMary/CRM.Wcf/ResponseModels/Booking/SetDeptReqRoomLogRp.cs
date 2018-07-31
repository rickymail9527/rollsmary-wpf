using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptReqRoomLogRp : BaseRp {
        [DataMember]
        public long RowID { get; set; }
    }
}