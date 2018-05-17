using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTaskSheetTypeRt : BaseRt {
        [DataMember]
        public string pDepartmentCode { get; set; }
        [DataMember]
        public string pCode { get; set; }

    }
}
