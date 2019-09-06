using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetSMSHotelChangeRt : BaseSMSRt {        
        [DataMember]
        public long? pHotelChangeRowId { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}