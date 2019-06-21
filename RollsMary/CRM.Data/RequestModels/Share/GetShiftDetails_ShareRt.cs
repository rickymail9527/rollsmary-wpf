using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetShiftDetails_ShareRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}