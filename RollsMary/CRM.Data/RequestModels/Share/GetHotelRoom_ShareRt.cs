using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetHotelRoom_ShareRt : BaseListRt {

        [DataMember]
        public char pStatus { get; set; }
    }
}