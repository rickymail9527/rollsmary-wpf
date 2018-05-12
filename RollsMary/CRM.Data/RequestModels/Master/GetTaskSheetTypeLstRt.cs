using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTaskSheetTypeLstRt :BaseListRt {
        [DataMember]
        public string pDepartmentCode { get; set; }
        [DataMember]
        public string  pParentCode { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
       
    }
}
