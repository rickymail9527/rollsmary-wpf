using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShiftByDepartmentRt : BaseRt {
        [DataMember]
        public string pDepartment { get; set; }
    }
}
