using System.Runtime.Serialization;
// 2.5 Get Task Sheet Type List (CRM)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetTaskSheetTypeRt {
        [DataMember]
        public string wDepartmentCode { get; set; }
        [DataMember]
        public string wLangCd { get; set; }
    }

}
