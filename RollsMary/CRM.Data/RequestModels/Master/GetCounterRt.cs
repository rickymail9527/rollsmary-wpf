using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetCounterRt : BaseListRt {
        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public int pRoomID { get; set; }

        [DataMember]
        public string pCountryCode { get; set; }

        [DataMember]
        public long pHotelRID { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pSearchKey { get; set; }
                
    }
}
