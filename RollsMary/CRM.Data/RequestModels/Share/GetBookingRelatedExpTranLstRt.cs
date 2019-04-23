using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetBookingRelatedExpTranLstRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pBookingRoomRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public char pStatus { get; set; }

    }
}
