using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomReportRp : BaseRp {
        [DataMember]
        public byte[] wData { get; set; }
    }
}