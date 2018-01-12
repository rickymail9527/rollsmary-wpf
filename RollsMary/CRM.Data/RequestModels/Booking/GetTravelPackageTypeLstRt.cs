using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTravelPackageTypeLstRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

}
