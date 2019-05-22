using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCRMBookingByBookingRefNoRt : BaseListRt {
        [DataMember]
        public string pBookingRefNo { get; set; }
    }
}
