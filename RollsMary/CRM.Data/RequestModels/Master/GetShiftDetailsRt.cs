using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShiftDetailsRt : BaseListRt
    {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}