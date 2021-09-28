using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetQuickTranRequestByStaffRt : BaseListRt {

        [DataMember]
        public long pFollowBy { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pDeviceUID { get; set; }
    }
}