using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetTaskSheetType_ShareRt : BaseRt {
        [DataMember]
        public string pDepartmentCode { get; set; }
        [DataMember]
        public string pCode { get; set; }

    }
}
