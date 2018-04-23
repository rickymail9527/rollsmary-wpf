using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetHotel_ShareRt : BaseListRt {

        [DataMember]
        public char pStatus { get; set; }
    }
}