using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRt : BaseListRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public string pDistrictCd { get; set; }

        [DataMember]
        public char? pIsBase { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }
    }
}