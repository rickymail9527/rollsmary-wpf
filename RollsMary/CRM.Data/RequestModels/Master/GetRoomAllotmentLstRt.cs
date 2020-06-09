using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRoomAllotmentLstRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}